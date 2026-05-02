# Service Blueprint

## Lanes

| Lane | Activity |
|---|---|
| Patient action | Wears SyncCare watch, continues daily activity, joins telemedicine if needed |
| Front-stage UI | Patient dashboard, nurse live monitoring, doctor dashboard, GraphRAG CDSS page |
| Back-stage system | Device API validation, risk classification, alert creation, audit logging |
| Support process/database | MySQL stores patients, devices, vital signs, alerts, AI chat history, and audit logs |
| AI/CDSS process | Export validated data, create clinical triplets, load Neo4j, retrieve graph evidence, return safe answer |

## Main Flow

1. Patient wears device.
2. Device sends vitals to `api/vitals_insert.php`.
3. PHP validates heart rate, SpO2, temperature, battery, fall detection, motion level, and timestamp.
4. Valid data is saved to MySQL.
5. SyncCare classifies risk and creates alerts when thresholds are crossed.
6. Nurse acknowledges or escalates alert.
7. Python graph builder exports MySQL facts into clinical triplets.
8. Neo4j stores Patient, Device, VitalSign, Alert, RiskLevel, ClinicalRule, Recommendation, and Staff nodes.
9. Doctor asks a CDSS question in GraphRAG mode.
10. FastAPI retrieves graph paths and clinical rules from Neo4j.
11. GraphRAG returns answer, safety notice, confidence, and evidence.
12. Doctor reviews recommendation and may start telemedicine/session/report workflow.

