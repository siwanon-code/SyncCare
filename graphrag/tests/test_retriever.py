from app.retriever import GraphRetriever


class FakeNeo4j:
    def query(self, cypher, parameters=None):
        if "HAS_RISK_LEVEL" in cypher:
            return [{
                "patient": {"patient_code": "PT-2026-00125", "risk_level": "red"},
                "risk": {"name": "red"},
                "devices": [{"name": "SyncCare Watch", "mac_address": "A4:B1:C2:D3:E4:F5"}],
                "vitals": [{"heart_rate": 125, "spo2": 88, "temperature": 37.2, "recorded_at": "now"}],
                "alerts": [{"alert_type": "hypoxemia_alert", "severity": "critical"}],
            }]
        if "ClinicalRule" in cypher:
            return [{
                "vital": {"spo2": 88},
                "rule": {"rule_id": "RULE_SPO2_LOW", "condition_type": "spo2", "operator": "<", "threshold": "90", "alert_type": "hypoxemia_alert"},
                "alert": {"alert_type": "hypoxemia_alert"},
                "recommendation": {"text": "Escalate immediately for clinical assessment."},
            }]
        return []


def test_patient_retrieval_returns_structured_evidence():
    retriever = GraphRetriever(FakeNeo4j())
    evidence = retriever.retrieve("Why high risk?", "PT-2026-00125")
    assert evidence
    assert evidence[0]["type"] == "graph_path"
    assert any("RULE_SPO2_LOW" in fact for fact in evidence[0]["facts"])


def test_cypher_matches_patient_by_code():
    cypher = GraphRetriever(FakeNeo4j()).patient_evidence_cypher()
    assert "patient_code" in cypher
    assert "HAS_VITAL" in cypher

