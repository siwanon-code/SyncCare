# Evaluation Plan

## Dataset

Evaluation inputs are stored in:

- `graphrag/data/evaluation_questions.csv`
- `graphrag/data/ground_truth_answers.csv`

The dataset covers risk explanation, clinical rule lookup, device lookup, graph path support, latest vital lookup, and insufficient-evidence safety behavior.

## Methods Compared

| Method | Retrieval Source | Expected Strength |
|---|---|---|
| Vanilla RAG | Keyword matching over local text chunks and CSV snippets | Simple rule/document lookup |
| GraphRAG | Neo4j graph paths over patients, vitals, alerts, rules, and recommendations | Relationship reasoning and evidence traceability |

## Metrics

Let TP be relevant tokens/facts returned, FP be unsupported or irrelevant returned tokens/facts, FN be relevant ground-truth tokens/facts not returned, and N be number of questions.

- Accuracy = correct questions / N.
- Precision = TP / (TP + FP).
- Recall = TP / (TP + FN).
- F1 = 2 * Precision * Recall / (Precision + Recall).
- TokenOverlap = overlapping answer tokens / ground-truth tokens.
- HallucinationRate = answers with unsupported claims / N.

## Hallucination Definition

A hallucination occurs when the answer includes clinical facts, patient facts, device facts, alert facts, or recommendations that are not present in retrieved evidence or the ground truth.

## Expected Result Table

| Method | Accuracy | Precision | Recall | F1 | BLEU_or_TokenOverlap | HallucinationRate |
|---|---:|---:|---:|---:|---:|---:|
| Vanilla RAG | lower | medium | lower | lower | lower | higher |
| GraphRAG | higher | higher | higher | higher | higher | lower |

GraphRAG is expected to outperform Vanilla RAG for patient-specific questions because it can traverse Patient -> VitalSign -> ClinicalRule -> Alert -> Recommendation paths.

