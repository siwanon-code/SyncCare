# Gap Analysis

## As-Is

SyncCare is a PHP/MySQL remote patient monitoring web application. It records device data, vital signs, alerts, telemedicine sessions, audit logs, and local AI document chunks. The current AI feature is useful for keyword-style document and system lookup, but it does not reason over patient-vital-alert-rule relationships.

## Gaps

| Area | Current Limitation | Impact |
|---|---|---|
| Data model | Clinical relationships are fragmented across MySQL tables | Hard to explain why a patient is high risk |
| AI retrieval | Keyword/local document search | Weak relationship reasoning and poor traceability |
| Evidence | Answers do not require graph paths | Higher hallucination risk |
| Clinical rules | Risk logic exists in PHP but is not represented as queryable knowledge | Rules cannot be reused by GraphRAG |
| Evaluation | No formal Vanilla RAG vs GraphRAG comparison | FinalExam metrics cannot be demonstrated |
| Security | Demo keys and AI settings need clearer placeholders | Risk of accidental secret exposure |

## To-Be

SyncCare becomes a Clinical Decision Support System (CDSS) with a separate Python intelligence layer:

ESP32/Wearable Device -> PHP API -> MySQL Operational DB -> Python Graph Builder -> Neo4j Knowledge Graph -> FastAPI GraphRAG Service -> PHP Doctor/Nurse CDSS Page.

## Benefits

- Better retrieval accuracy through patient-vital-alert-rule graph traversal.
- Evidence traceability using Neo4j paths and facts.
- Safer clinical answers with an insufficient-evidence fallback.
- Lower hallucination risk because generated answers are constrained to retrieved evidence.
- Clear comparison between Vanilla RAG text retrieval and GraphRAG relationship retrieval.

