from __future__ import annotations

from typing import Any

from .neo4j_client import Neo4jClient


class GraphRetriever:
    def __init__(self, neo4j_client: Neo4jClient) -> None:
        self.neo4j = neo4j_client

    def retrieve(self, question: str, patient_code: str | None = None) -> list[dict[str, Any]]:
        question_l = question.lower()
        evidence: list[dict[str, Any]] = []
        if patient_code:
            evidence.extend(self.retrieve_patient_context(patient_code))
        if any(term in question_l for term in ["spo2", "oxygen", "hypoxemia"]):
            evidence.extend(self.retrieve_rules("spo2"))
        if any(term in question_l for term in ["heart", "tachycardia", "bradycardia", "hr"]):
            evidence.extend(self.retrieve_rules("heart_rate"))
        if "fall" in question_l:
            evidence.extend(self.retrieve_rules("fall_detected"))
        if any(term in question_l for term in ["temperature", "fever"]):
            evidence.extend(self.retrieve_rules("temperature"))
        if not evidence and not patient_code:
            evidence.extend(self.retrieve_general(question_l))
        return evidence

    def patient_evidence_cypher(self) -> str:
        return """
        MATCH (p:Patient {patient_code: $patient_code})
        OPTIONAL MATCH (p)-[:HAS_RISK_LEVEL]->(risk:RiskLevel)
        OPTIONAL MATCH (p)-[:ASSIGNED_DEVICE]->(device:Device)
        OPTIONAL MATCH (p)-[:HAS_VITAL]->(vital:VitalSign)
        WITH p, risk, collect(DISTINCT device) AS devices, vital
        ORDER BY vital.recorded_at DESC
        WITH p, risk, devices, collect(vital)[0..5] AS vitals
        OPTIONAL MATCH (p)-[:HAS_ALERT]->(alert:Alert)
        WITH p, risk, devices, vitals, collect(DISTINCT alert)[0..8] AS alerts
        RETURN p AS patient, risk, devices, vitals, alerts
        """

    def triggered_rule_cypher(self) -> str:
        return """
        MATCH (p:Patient {patient_code: $patient_code})-[:HAS_VITAL]->(v:VitalSign)
        WITH p, v ORDER BY v.recorded_at DESC LIMIT 5
        MATCH (r:ClinicalRule)-[:EVALUATES]->(:VitalSign)
        WHERE
          (r.condition_type = 'heart_rate' AND (
            (r.operator = '>' AND toFloat(v.heart_rate) > toFloat(r.threshold)) OR
            (r.operator = '<' AND toFloat(v.heart_rate) < toFloat(r.threshold))
          ))
          OR
          (r.condition_type = 'spo2' AND (
            (r.operator = '>' AND toFloat(v.spo2) > toFloat(r.threshold)) OR
            (r.operator = '<' AND toFloat(v.spo2) < toFloat(r.threshold))
          ))
          OR
          (r.condition_type = 'temperature' AND (
            (r.operator = '>' AND toFloat(v.temperature) > toFloat(r.threshold)) OR
            (r.operator = '<' AND toFloat(v.temperature) < toFloat(r.threshold))
          ))
          OR
          (r.condition_type = 'fall_detected' AND r.operator = '==' AND
            toString(v.fall_detected) = toString(r.threshold))
        OPTIONAL MATCH (r)-[:TRIGGERS_ALERT_TYPE]->(rule_alert:Alert)
        OPTIONAL MATCH (r)-[:RECOMMENDS]->(rec:Recommendation)
        RETURN v AS vital, r AS rule, rule_alert AS alert, rec AS recommendation
        """

    def retrieve_patient_context(self, patient_code: str) -> list[dict[str, Any]]:
        rows = self.neo4j.query(self.patient_evidence_cypher(), {"patient_code": patient_code})
        rule_rows = self.neo4j.query(self.triggered_rule_cypher(), {"patient_code": patient_code})
        facts: list[str] = []
        raw: list[dict[str, Any]] = []
        for row in rows:
            patient = dict(row.get("patient") or {})
            risk = dict(row.get("risk") or {})
            devices = [dict(device) for device in row.get("devices") or [] if device is not None]
            vitals = [dict(vital) for vital in row.get("vitals") or [] if vital is not None]
            alerts = [dict(alert) for alert in row.get("alerts") or [] if alert is not None]
            raw.append({"patient": patient, "risk": risk, "devices": devices, "vitals": vitals, "alerts": alerts})
            if patient:
                facts.append(f"Patient {patient.get('patient_code')} risk level is {patient.get('risk_level') or risk.get('name')}.")
            for device in devices:
                facts.append(f"Assigned device {device.get('name')} ({device.get('mac_address')}).")
            for vital in vitals:
                facts.append(
                    "VitalSign "
                    f"recorded_at={vital.get('recorded_at')} heart_rate={vital.get('heart_rate')} "
                    f"spo2={vital.get('spo2')} temperature={vital.get('temperature')} "
                    f"fall_detected={vital.get('fall_detected')}."
                )
            for alert in alerts:
                facts.append(f"Alert {alert.get('alert_type') or alert.get('name')} severity={alert.get('severity')} status={alert.get('status')}.")
        for row in rule_rows:
            rule = dict(row.get("rule") or {})
            alert = dict(row.get("alert") or {})
            recommendation = dict(row.get("recommendation") or {})
            vital = dict(row.get("vital") or {})
            raw.append({"triggered_vital": vital, "rule": rule, "alert": alert, "recommendation": recommendation})
            if rule:
                facts.append(
                    f"ClinicalRule {rule.get('rule_id')} evaluates {rule.get('condition_type')} "
                    f"{rule.get('operator')} {rule.get('threshold')} and triggers {rule.get('alert_type')}."
                )
            if recommendation:
                facts.append(f"Recommendation: {recommendation.get('text') or recommendation.get('name')}.")
        if not facts:
            return []
        return [{
            "type": "graph_path",
            "source": "Neo4j",
            "path": "Patient -> VitalSign -> ClinicalRule -> Alert -> Recommendation",
            "facts": facts,
            "raw": raw,
        }]

    def retrieve_rules(self, condition_type: str) -> list[dict[str, Any]]:
        rows = self.neo4j.query(
            """
            MATCH (r:ClinicalRule {condition_type: $condition_type})
            OPTIONAL MATCH (r)-[:TRIGGERS_ALERT_TYPE]->(alert:Alert)
            OPTIONAL MATCH (r)-[:RECOMMENDS]->(rec:Recommendation)
            RETURN r AS rule, alert, rec AS recommendation
            ORDER BY r.rule_id
            """,
            {"condition_type": condition_type},
        )
        facts: list[str] = []
        raw: list[dict[str, Any]] = []
        for row in rows:
            rule = dict(row.get("rule") or {})
            alert = dict(row.get("alert") or {})
            recommendation = dict(row.get("recommendation") or {})
            raw.append({"rule": rule, "alert": alert, "recommendation": recommendation})
            facts.append(
                f"ClinicalRule {rule.get('rule_id')} says {rule.get('condition_type')} "
                f"{rule.get('operator')} {rule.get('threshold')} has severity {rule.get('severity')} "
                f"and triggers {rule.get('alert_type')}."
            )
            if recommendation:
                facts.append(f"Recommendation: {recommendation.get('text') or recommendation.get('name')}.")
        if not facts:
            return []
        return [{
            "type": "graph_path",
            "source": "Neo4j",
            "path": "ClinicalRule -> Alert -> Recommendation",
            "facts": facts,
            "raw": raw,
        }]

    def retrieve_general(self, question_l: str) -> list[dict[str, Any]]:
        if "insufficient" in question_l or "unsupported" in question_l:
            return [{
                "type": "safety_policy",
                "source": "SyncCare safety.py",
                "path": "SafetyPolicy -> InsufficientEvidenceResponse",
                "facts": [
                    "If the Knowledge Graph does not contain supporting evidence, SyncCare GraphRAG returns insufficient evidence.",
                    "Clinical answers must include the clinical decision support notice and must not provide definitive treatment orders.",
                ],
                "raw": [],
            }]
        return []

