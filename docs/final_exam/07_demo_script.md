# Demo Script

1. Login as doctor or admin.
2. Open `http://localhost/SyncCare/graphrag_demo.php`.
3. Start services:

```bash
copy .env.example .env
docker compose up -d --build
```

4. Build the graph:

```bash
curl -X POST http://localhost:8001/graph/build -H "Content-Type: application/json" -d "{\"include_mysql\":true,\"include_static_rules\":true}"
```

5. Ask GraphRAG:

```text
Why is patient PT-2026-00125 high risk?
```

6. Show the evidence path:

```text
Patient -> VitalSign -> ClinicalRule -> Alert -> Recommendation
```

7. Ask a rule question:

```text
What should the system recommend when SpO2 is below 90?
```

8. Run evaluation:

```bash
curl -X POST http://localhost:8001/evaluate
```

9. Show the comparison table for GraphRAG vs Vanilla RAG.

10. Demonstrate safety:

```text
What should the system do if there is insufficient graph evidence?
```

Expected answer includes "Clinical decision support only" and insufficient evidence behavior.

