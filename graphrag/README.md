# SyncCare GraphRAG/CDSS Service

This service adds a FastAPI and Neo4j intelligence layer beside the existing PHP/MySQL SyncCare app. It builds a clinical Knowledge Graph from static clinical rules, demo-safe triplets, and optional MySQL operational data.

## Run

```bash
cd SyncCare
copy .env.example .env
docker compose up -d --build
```

Then open:

- FastAPI health: `http://localhost:8001/health`
- Neo4j Browser: `http://localhost:7474`

## Build the Graph

```bash
curl -X POST http://localhost:8001/graph/build ^
  -H "Content-Type: application/json" ^
  -d "{\"include_mysql\":true,\"include_static_rules\":true}"
```

## Query

```bash
curl -X POST http://localhost:8001/query ^
  -H "Content-Type: application/json" ^
  -d "{\"question\":\"Why is patient PT-2026-00125 high risk?\",\"patient_code\":\"PT-2026-00125\",\"mode\":\"graphrag\"}"
```

All answers include a clinical decision support notice, graph evidence, and an insufficient-evidence fallback when the graph does not support the answer.

## Evaluate

```bash
python scripts/run_evaluation.py
```

The evaluator writes:

- `graphrag/evaluation_results.json`
- `graphrag/evaluation_results.csv`

