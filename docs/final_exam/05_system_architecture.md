# System Architecture

## Text Architecture Diagram

```text
ESP32/Wearable Device
  -> PHP API
  -> MySQL Operational DB
  -> Python Graph Builder
  -> Neo4j Knowledge Graph
  -> FastAPI GraphRAG Service
  -> PHP Doctor Dashboard / CDSS Chat
  -> Doctor/Nurse decision support
```

## Components

| Component | Responsibility |
|---|---|
| PHP/XAMPP app | Existing dashboards, device API, alerts, reports, telemedicine, RBAC |
| MySQL/MariaDB | Operational records for users, patients, devices, vitals, alerts, documents, audit logs |
| Graph builder | Converts validated operational data and clinical CSV rules into graph nodes/relationships |
| Neo4j | Stores patient-vital-alert-risk-rule-recommendation relationships |
| FastAPI GraphRAG | Provides `/health`, `/graph/build`, `/query`, `/query/vanilla`, and `/evaluate` |
| PHP adapter | `api/graphrag_query.php` calls FastAPI from the server side |
| CDSS page | `graphrag_demo.php` shows answer, safety notice, confidence, and evidence |

## Knowledge Graph Model

Node labels: Patient, User, Device, VitalSign, Alert, RiskLevel, ClinicalRule, Symptom, Disease, Medication, Recommendation, Staff.

Core relationships:

- `(:Patient)-[:ASSIGNED_DEVICE]->(:Device)`
- `(:Device)-[:RECORDED]->(:VitalSign)`
- `(:Patient)-[:HAS_VITAL]->(:VitalSign)`
- `(:VitalSign)-[:TRIGGERS]->(:Alert)`
- `(:Patient)-[:HAS_ALERT]->(:Alert)`
- `(:Patient)-[:HAS_RISK_LEVEL]->(:RiskLevel)`
- `(:ClinicalRule)-[:EVALUATES]->(:VitalSign)`
- `(:ClinicalRule)-[:TRIGGERS_ALERT_TYPE]->(:Alert)`
- `(:ClinicalRule)-[:RECOMMENDS]->(:Recommendation)`
- `(:Staff)-[:MONITORS]->(:Patient)`

