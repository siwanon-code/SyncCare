from __future__ import annotations

import csv
import logging
import re
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import pandas as pd

from .config import Settings, get_settings
from .mysql_client import MySQLClient, MySQLUnavailable
from .neo4j_client import Neo4jClient

logger = logging.getLogger(__name__)

ALLOWED_LABELS = {
    "Patient",
    "User",
    "Device",
    "VitalSign",
    "Alert",
    "RiskLevel",
    "ClinicalRule",
    "Symptom",
    "Disease",
    "Medication",
    "Recommendation",
    "Staff",
}

RELATIONSHIP_ALIASES = {
    "TRIGGERS_ALERT": "TRIGGERS",
    "TRIGGERS_ALERT_TYPE": "TRIGGERS_ALERT_TYPE",
    "RECORDED_BY": "RECORDED_BY",
    "RECORDED": "RECORDED",
    "HAS_RISK_LEVEL": "HAS_RISK_LEVEL",
    "RECOMMENDS": "RECOMMENDS",
    "ASSIGNED_DEVICE": "ASSIGNED_DEVICE",
    "HAS_VITAL": "HAS_VITAL",
    "HAS_ALERT": "HAS_ALERT",
    "EVALUATES": "EVALUATES",
    "HAS_DISEASE": "HAS_DISEASE",
    "TAKES_MEDICATION": "TAKES_MEDICATION",
    "HAS_SYMPTOM": "HAS_SYMPTOM",
    "MONITORS": "MONITORS",
    "HAS_SEVERITY": "HAS_SEVERITY",
}


def safe_relationship(predicate: str) -> str:
    candidate = re.sub(r"[^A-Za-z0-9_]", "_", predicate.strip().upper())
    candidate = RELATIONSHIP_ALIASES.get(candidate, candidate)
    if not re.match(r"^[A-Z][A-Z0-9_]*$", candidate):
        return "RELATED_TO"
    return candidate[:80]


def safe_label(label: str) -> str:
    return label if label in ALLOWED_LABELS else "ClinicalRule"


def infer_label(name: str) -> str:
    value = name.lower()
    if value.startswith("pt-") or value == "patient" or "patient" in value:
        return "Patient"
    if value == "user" or value.startswith("user:"):
        return "User"
    if value == "staff" or value.startswith("staff:"):
        return "Staff"
    if "device" in value or "watch" in value or re.match(r"^[0-9a-f]{2}(:[0-9a-f]{2}){5}$", value):
        return "Device"
    if any(term in value for term in ["vital", "heart", "spo2", "temperature", "fall"]):
        return "VitalSign"
    if "alert" in value or "tachycardia" in value or "hypoxemia" in value:
        return "Alert"
    if "risk" in value or value in {"green", "yellow", "red", "critical", "high", "medium", "low"}:
        return "RiskLevel"
    if "medication" in value or "drug" in value:
        return "Medication"
    if "disease" in value or "hypertension" in value or "diabetes" in value:
        return "Disease"
    if "symptom" in value:
        return "Symptom"
    if "recommend" in value or "check" in value or "assessment" in value:
        return "Recommendation"
    return "ClinicalRule"


def node_id(label: str, value: Any) -> str:
    text = str(value).strip()
    if ":" in text and text.split(":", 1)[0] in ALLOWED_LABELS:
        return text
    return f"{label}:{text}"


def validate_vital_sign(row: dict[str, Any]) -> tuple[bool, list[str]]:
    reasons: list[str] = []

    def _float(name: str, minimum: float, maximum: float, required: bool = True) -> float | None:
        raw = row.get(name)
        if raw in (None, ""):
            if required:
                reasons.append(f"{name} is required")
            return None
        try:
            value = float(raw)
        except (TypeError, ValueError):
            reasons.append(f"{name} must be numeric")
            return None
        if not (minimum <= value <= maximum):
            reasons.append(f"{name} out of range {minimum}-{maximum}")
        return value

    def _integer(name: str, minimum: int, maximum: int) -> int | None:
        value = _float(name, minimum, maximum)
        if value is None:
            return None
        if int(value) != value:
            reasons.append(f"{name} must be an integer")
        return int(value)

    _integer("heart_rate", 30, 220)
    _float("spo2", 0, 100)
    _float("temperature", 30.0, 45.0)
    _float("battery_level", 0, 100)

    fall = row.get("fall_detected")
    if isinstance(fall, bool):
        pass
    elif str(fall).strip().lower() not in {"0", "1", "true", "false"}:
        reasons.append("fall_detected must be boolean")

    motion = str(row.get("motion_level", "")).strip().lower()
    if motion not in {"none", "low", "medium", "high"}:
        reasons.append("motion_level must be none, low, medium, or high")

    recorded_at = row.get("recorded_at")
    if recorded_at not in (None, ""):
        if isinstance(recorded_at, datetime):
            pass
        else:
            try:
                datetime.fromisoformat(str(recorded_at).replace("Z", "+00:00"))
            except ValueError:
                reasons.append("recorded_at must be a valid datetime")

    return len(reasons) == 0, reasons


def normalize_bool(value: Any) -> bool:
    if isinstance(value, bool):
        return value
    return str(value).strip().lower() in {"1", "true", "yes", "on"}


class GraphBuilder:
    def __init__(
        self,
        neo4j_client: Neo4jClient | None = None,
        mysql_client: MySQLClient | None = None,
        settings: Settings | None = None,
    ) -> None:
        self.settings = settings or get_settings()
        self.neo4j = neo4j_client or Neo4jClient(self.settings)
        self.mysql = mysql_client or MySQLClient(self.settings)

    def close(self) -> None:
        self.neo4j.close()

    def create_constraints(self) -> None:
        for label in ALLOWED_LABELS:
            self.neo4j.query(
                f"CREATE CONSTRAINT {label.lower()}_id IF NOT EXISTS "
                f"FOR (n:{label}) REQUIRE n.id IS UNIQUE"
            )
        self.neo4j.query(
            "CREATE INDEX patient_code IF NOT EXISTS FOR (p:Patient) ON (p.patient_code)"
        )
        self.neo4j.query(
            "CREATE INDEX rule_condition IF NOT EXISTS FOR (r:ClinicalRule) ON (r.condition_type)"
        )

    def merge_node(self, label: str, identity: str, properties: dict[str, Any]) -> None:
        label = safe_label(label)
        props = {"id": identity, **properties}
        self.neo4j.query(
            f"MERGE (n:{label} {{id: $id}}) SET n += $props",
            {"id": identity, "props": props},
        )

    def merge_relationship(
        self,
        start_label: str,
        start_id: str,
        predicate: str,
        end_label: str,
        end_id: str,
        source: str,
    ) -> None:
        start_label = safe_label(start_label)
        end_label = safe_label(end_label)
        rel = safe_relationship(predicate)
        self.neo4j.query(
            f"""
            MATCH (s:{start_label} {{id: $start_id}})
            MATCH (o:{end_label} {{id: $end_id}})
            MERGE (s)-[r:{rel}]->(o)
            SET r.source = $source, r.updated_at = datetime()
            """,
            {"start_id": start_id, "end_id": end_id, "source": source},
        )

    def load_triplets(self, csv_path: Path) -> dict[str, int]:
        loaded_nodes: set[str] = set()
        relationships = 0
        if not csv_path.exists():
            return {"nodes": 0, "relationships": 0}

        with csv_path.open("r", encoding="utf-8", newline="") as handle:
            reader = csv.DictReader(handle)
            for row in reader:
                subject = row["subject"].strip()
                predicate = row["predicate"].strip()
                obj = row["object"].strip()
                source = row.get("source", "clinical_triplets").strip() or "clinical_triplets"
                subject_label = infer_label(subject)
                object_label = infer_label(obj)
                subject_id = node_id(subject_label, subject)
                object_id = node_id(object_label, obj)
                self.merge_node(subject_label, subject_id, self._default_node_props(subject_label, subject, source))
                self.merge_node(object_label, object_id, self._default_node_props(object_label, obj, source))
                loaded_nodes.update({subject_id, object_id})
                self.merge_relationship(subject_label, subject_id, predicate, object_label, object_id, source)
                relationships += 1
        logger.info("Loaded %s nodes and %s relationships from %s", len(loaded_nodes), relationships, csv_path)
        return {"nodes": len(loaded_nodes), "relationships": relationships}

    def load_clinical_rules(self, csv_path: Path) -> dict[str, int]:
        if not csv_path.exists():
            return {"rules": 0, "relationships": 0}
        rules = pd.read_csv(csv_path)
        relationships = 0
        for _, row in rules.iterrows():
            rule_id = str(row["rule_id"])
            condition = str(row["condition_type"])
            threshold = str(row["threshold"]).lower() if condition == "fall_detected" else str(row["threshold"])
            alert_type = str(row["alert_type"])
            recommendation = str(row["recommendation"])
            severity = str(row["severity"])
            rule_node_id = node_id("ClinicalRule", rule_id)
            vital_node_id = node_id("VitalSign", condition)
            alert_node_id = node_id("Alert", alert_type)
            recommendation_id = node_id("Recommendation", rule_id)
            risk_id = node_id("RiskLevel", severity)

            self.merge_node("ClinicalRule", rule_node_id, {
                "rule_id": rule_id,
                "name": rule_id,
                "condition_type": condition,
                "operator": str(row["operator"]),
                "threshold": threshold,
                "severity": severity,
                "alert_type": alert_type,
                "source": "clinical_rules",
            })
            self.merge_node("VitalSign", vital_node_id, {
                "name": condition,
                "vital_type": condition,
                "source": "clinical_rules",
            })
            self.merge_node("Alert", alert_node_id, {
                "name": alert_type,
                "alert_type": alert_type,
                "severity": severity,
                "source": "clinical_rules",
            })
            self.merge_node("Recommendation", recommendation_id, {
                "name": recommendation,
                "text": recommendation,
                "source": "clinical_rules",
            })
            self.merge_node("RiskLevel", risk_id, {
                "name": severity,
                "severity": severity,
                "source": "clinical_rules",
            })
            self.merge_relationship("ClinicalRule", rule_node_id, "EVALUATES", "VitalSign", vital_node_id, "clinical_rules")
            self.merge_relationship("ClinicalRule", rule_node_id, "TRIGGERS_ALERT_TYPE", "Alert", alert_node_id, "clinical_rules")
            self.merge_relationship("ClinicalRule", rule_node_id, "RECOMMENDS", "Recommendation", recommendation_id, "clinical_rules")
            self.merge_relationship("Alert", alert_node_id, "HAS_SEVERITY", "RiskLevel", risk_id, "clinical_rules")
            relationships += 4
        return {"rules": len(rules), "relationships": relationships}

    def export_mysql_triplets(self, output_path: Path | None = None) -> dict[str, Any]:
        output_path = output_path or self.settings.data_dir / "generated_patient_triplets.csv"
        dataset = self.mysql.fetch_operational_dataset()
        triplets = self.mysql_dataset_to_triplets(dataset)
        output_path.parent.mkdir(parents=True, exist_ok=True)
        with output_path.open("w", encoding="utf-8", newline="") as handle:
            writer = csv.DictWriter(handle, fieldnames=["subject", "predicate", "object", "source"])
            writer.writeheader()
            writer.writerows(triplets)
        return {"path": str(output_path), "triplets": len(triplets)}

    def mysql_dataset_to_triplets(self, dataset: dict[str, list[dict[str, Any]]]) -> list[dict[str, str]]:
        patients = {int(row["id"]): row for row in dataset.get("patients", [])}
        devices = {int(row["id"]): row for row in dataset.get("devices", [])}
        triplets: list[dict[str, str]] = []

        def add(subject: str, predicate: str, obj: str, source: str = "mysql_export") -> None:
            triplets.append({"subject": subject, "predicate": predicate, "object": obj, "source": source})

        for patient in patients.values():
            code = str(patient["patient_code"])
            add(code, "HAS_RISK_LEVEL", str(patient.get("risk_level") or "unknown"))
            for disease in self._split_list(patient.get("chronic_diseases")):
                add(code, "HAS_DISEASE", disease)
            for med in self._split_list(patient.get("current_medications")):
                add(code, "TAKES_MEDICATION", med)
            if patient.get("doctor_id"):
                add(f"Staff:{patient['doctor_id']}", "MONITORS", code)
            if patient.get("nurse_id"):
                add(f"Staff:{patient['nurse_id']}", "MONITORS", code)

        for device in dataset.get("devices", []):
            patient = patients.get(int(device["patient_id"] or 0))
            if patient:
                add(str(patient["patient_code"]), "ASSIGNED_DEVICE", str(device["mac_address"]))

        for vital in dataset.get("vitals", []):
            valid, reasons = validate_vital_sign(vital)
            if int(vital.get("is_valid") or 0) != 1:
                valid = False
                reasons.append(vital.get("invalid_reason") or "marked invalid in MySQL")
            if not valid:
                logger.warning("Skipping invalid vital during triplet export: vital %s: %s", vital.get("id"), "; ".join(reasons))
                continue
            patient = patients.get(int(vital["patient_id"] or 0))
            if patient:
                add(str(patient["patient_code"]), "HAS_VITAL", f"VitalSign:{vital['id']}")
            device = devices.get(int(vital["device_id"] or 0))
            add(str(device["mac_address"]) if device else f"Device:{vital['device_id']}", "RECORDED", f"VitalSign:{vital['id']}")

        for alert in dataset.get("alerts", []):
            patient = patients.get(int(alert["patient_id"] or 0))
            if patient:
                add(str(patient["patient_code"]), "HAS_ALERT", f"Alert:{alert['id']}")
        return triplets

    def load_mysql_operational_graph(self) -> dict[str, Any]:
        dataset = self.mysql.fetch_operational_dataset()
        invalid = 0
        invalid_reasons: list[str] = []
        patients = {int(row["id"]): row for row in dataset.get("patients", [])}
        devices = {int(row["id"]): row for row in dataset.get("devices", [])}
        latest_vital_by_patient: dict[int, str] = {}
        nodes = 0
        relationships = 0

        for patient in patients.values():
            patient_id = node_id("Patient", patient["patient_code"])
            self.merge_node("Patient", patient_id, {
                "patient_code": patient["patient_code"],
                "name": patient["full_name"],
                "risk_level": patient.get("risk_level"),
                "source": "mysql",
            })
            risk_id = node_id("RiskLevel", patient.get("risk_level") or "unknown")
            self.merge_node("RiskLevel", risk_id, {"name": patient.get("risk_level") or "unknown", "source": "mysql"})
            self.merge_relationship("Patient", patient_id, "HAS_RISK_LEVEL", "RiskLevel", risk_id, "mysql")
            relationships += 1
            nodes += 2
            for disease in self._split_list(patient.get("chronic_diseases")):
                disease_id = node_id("Disease", disease)
                self.merge_node("Disease", disease_id, {"name": disease, "source": "mysql"})
                self.merge_relationship("Patient", patient_id, "HAS_DISEASE", "Disease", disease_id, "mysql")
            for medication in self._split_list(patient.get("current_medications")):
                medication_id = node_id("Medication", medication)
                self.merge_node("Medication", medication_id, {"name": medication, "source": "mysql"})
                self.merge_relationship("Patient", patient_id, "TAKES_MEDICATION", "Medication", medication_id, "mysql")

        for staff in dataset.get("staff", []):
            staff_id = node_id("Staff", staff["id"])
            self.merge_node("Staff", staff_id, {
                "name": staff["full_name"],
                "role": staff["role"],
                "email": staff["email"],
                "source": "mysql",
            })
            for patient in patients.values():
                if staff["id"] in {patient.get("doctor_id"), patient.get("nurse_id")}:
                    self.merge_relationship("Staff", staff_id, "MONITORS", "Patient", node_id("Patient", patient["patient_code"]), "mysql")

        for device in devices.values():
            device_id = node_id("Device", device["mac_address"])
            self.merge_node("Device", device_id, {
                "name": device["device_name"],
                "mac_address": device["mac_address"],
                "battery_level": device.get("battery_level"),
                "status": device.get("status"),
                "source": "mysql",
            })
            patient = patients.get(int(device["patient_id"] or 0))
            if patient:
                self.merge_relationship("Patient", node_id("Patient", patient["patient_code"]), "ASSIGNED_DEVICE", "Device", device_id, "mysql")
                relationships += 1

        for vital in dataset.get("vitals", []):
            valid, reasons = validate_vital_sign(vital)
            if int(vital.get("is_valid") or 0) != 1:
                valid = False
                reasons.append(vital.get("invalid_reason") or "marked invalid in MySQL")
            if not valid:
                invalid += 1
                reason_text = f"vital {vital.get('id')}: {'; '.join(reasons)}"
                invalid_reasons.append(reason_text)
                logger.warning("Skipping invalid vital sign evidence: %s", reason_text)
                continue
            patient = patients.get(int(vital["patient_id"] or 0))
            device = devices.get(int(vital["device_id"] or 0))
            vital_id = node_id("VitalSign", vital["id"])
            self.merge_node("VitalSign", vital_id, {
                "name": f"VitalSign {vital['id']}",
                "heart_rate": int(vital["heart_rate"]),
                "spo2": float(vital["spo2"]),
                "temperature": float(vital["temperature"]),
                "battery_level": float(vital["battery_level"]),
                "fall_detected": normalize_bool(vital["fall_detected"]),
                "motion_level": vital["motion_level"],
                "recorded_at": str(vital["recorded_at"]),
                "source": "mysql",
            })
            if patient:
                patient_id = node_id("Patient", patient["patient_code"])
                self.merge_relationship("Patient", patient_id, "HAS_VITAL", "VitalSign", vital_id, "mysql")
                latest_vital_by_patient.setdefault(int(patient["id"]), vital_id)
                relationships += 1
            if device:
                self.merge_relationship("Device", node_id("Device", device["mac_address"]), "RECORDED", "VitalSign", vital_id, "mysql")
                relationships += 1

        for alert in dataset.get("alerts", []):
            alert_id = node_id("Alert", alert["id"])
            self.merge_node("Alert", alert_id, {
                "name": alert["alert_type"],
                "alert_type": alert["alert_type"],
                "severity": alert["severity"],
                "message": alert["message"],
                "status": alert["status"],
                "created_at": str(alert["created_at"]),
                "source": "mysql",
            })
            patient = patients.get(int(alert["patient_id"] or 0))
            if patient:
                patient_id = node_id("Patient", patient["patient_code"])
                self.merge_relationship("Patient", patient_id, "HAS_ALERT", "Alert", alert_id, "mysql")
                vital_id = latest_vital_by_patient.get(int(patient["id"]))
                if vital_id:
                    self.merge_relationship("VitalSign", vital_id, "TRIGGERS", "Alert", alert_id, "mysql")
                relationships += 1
        return {
            "nodes_estimated": nodes,
            "relationships_estimated": relationships,
            "invalid_vitals": invalid,
            "invalid_reasons": invalid_reasons[:20],
        }

    def seed_demo_graph(self) -> dict[str, int]:
        now = datetime.now(timezone.utc).isoformat()
        patient_id = node_id("Patient", "PT-2026-00125")
        device_id = node_id("Device", "A4:B1:C2:D3:E4:F5")
        vital_id = node_id("VitalSign", "DEMO-LOW-SPO2-HR")
        risk_id = node_id("RiskLevel", "red")
        spo2_alert_id = node_id("Alert", "hypoxemia_alert")
        hr_alert_id = node_id("Alert", "tachycardia_alert")
        self.merge_node("Patient", patient_id, {
            "patient_code": "PT-2026-00125",
            "name": "John Smith",
            "risk_level": "red",
            "source": "demo_seed",
        })
        self.merge_node("Device", device_id, {
            "name": "SyncCare Watch",
            "mac_address": "A4:B1:C2:D3:E4:F5",
            "battery_level": 87,
            "source": "demo_seed",
        })
        self.merge_node("VitalSign", vital_id, {
            "name": "Demo abnormal vital sign",
            "heart_rate": 125,
            "spo2": 88,
            "temperature": 37.2,
            "battery_level": 87,
            "fall_detected": False,
            "motion_level": "medium",
            "recorded_at": now,
            "source": "demo_seed",
        })
        self.merge_node("RiskLevel", risk_id, {"name": "red", "severity": "high", "source": "demo_seed"})
        self.merge_node("Alert", spo2_alert_id, {
            "name": "hypoxemia_alert",
            "alert_type": "hypoxemia_alert",
            "severity": "critical",
            "message": "SpO2 below 90 percent",
            "source": "demo_seed",
        })
        self.merge_node("Alert", hr_alert_id, {
            "name": "tachycardia_alert",
            "alert_type": "tachycardia_alert",
            "severity": "high",
            "message": "Heart rate above 120 bpm",
            "source": "demo_seed",
        })
        self.merge_relationship("Patient", patient_id, "ASSIGNED_DEVICE", "Device", device_id, "demo_seed")
        self.merge_relationship("Device", device_id, "RECORDED", "VitalSign", vital_id, "demo_seed")
        self.merge_relationship("Patient", patient_id, "HAS_VITAL", "VitalSign", vital_id, "demo_seed")
        self.merge_relationship("Patient", patient_id, "HAS_RISK_LEVEL", "RiskLevel", risk_id, "demo_seed")
        self.merge_relationship("Patient", patient_id, "HAS_ALERT", "Alert", spo2_alert_id, "demo_seed")
        self.merge_relationship("Patient", patient_id, "HAS_ALERT", "Alert", hr_alert_id, "demo_seed")
        self.merge_relationship("VitalSign", vital_id, "TRIGGERS", "Alert", spo2_alert_id, "demo_seed")
        self.merge_relationship("VitalSign", vital_id, "TRIGGERS", "Alert", hr_alert_id, "demo_seed")
        return {"nodes": 6, "relationships": 8}

    def build(self, include_mysql: bool = True, include_static_rules: bool = True) -> dict[str, Any]:
        self.create_constraints()
        summary: dict[str, Any] = {"include_mysql": include_mysql, "include_static_rules": include_static_rules}
        if include_static_rules:
            summary["clinical_triplets"] = self.load_triplets(self.settings.data_dir / "clinical_triplets.csv")
            summary["clinical_rules"] = self.load_clinical_rules(self.settings.data_dir / "clinical_rules.csv")
        if include_mysql:
            try:
                summary["mysql_export"] = self.export_mysql_triplets()
                summary["generated_patient_triplets"] = self.load_triplets(Path(summary["mysql_export"]["path"]))
                summary["mysql_graph"] = self.load_mysql_operational_graph()
            except MySQLUnavailable as exc:
                summary["mysql_warning"] = str(exc)
        if include_static_rules:
            summary["demo_seed"] = self.seed_demo_graph()
        return summary

    def _default_node_props(self, label: str, name: str, source: str) -> dict[str, Any]:
        props: dict[str, Any] = {"name": name, "source": source}
        if label == "Patient":
            props["patient_code"] = name
        if label == "Alert":
            props["alert_type"] = name
        if label == "RiskLevel":
            props["severity"] = name
        return props

    def _split_list(self, value: Any) -> list[str]:
        if value in (None, ""):
            return []
        return [item.strip() for item in re.split(r"[,;\n]+", str(value)) if item.strip()]
