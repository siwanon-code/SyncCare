# SyncCare Project Structure

## FinalExam GraphRAG/CDSS Additions

```text
SyncCare/
|-- graphrag/
|   |-- app/                  FastAPI GraphRAG/CDSS source code
|   |-- data/                 clinical rules, triplets, evaluation CSV files
|   |-- scripts/              graph loading, MySQL export, evaluation scripts
|   |-- tests/                Python unit tests
|   |-- Dockerfile
|   |-- requirements.txt
|   `-- README.md
|-- docs/
|   |-- final_exam/           process design and demo deliverables
|   `-- report/               IEEE/Overleaf LaTeX report scaffold
|-- api/graphrag_query.php    PHP server-side adapter for FastAPI GraphRAG
|-- public/pages/graphrag_demo.php
|-- docker-compose.yml        Neo4j and GraphRAG API services
`-- .env.example              placeholder environment template
```

The GraphRAG layer is intentionally separate from the PHP application. The PHP app keeps handling login, dashboards, device ingestion, alerts, telemedicine, and audit logs. FastAPI handles graph build, graph retrieval, deterministic answer generation, safety fallback, and Vanilla RAG vs GraphRAG evaluation.

```text
SyncCare/
├─ app/
│  ├─ Controllers/      Application and API controllers
│  ├─ Core/             Lightweight MVC core classes
│  ├─ Models/           Database models and business data access
│  └─ Views/
│     ├─ layout/        Shared layout, navbar, sidebar, form partials
│     └─ pages/         Page view templates
├─ api/                 Public API entry points kept for XAMPP URLs
├─ config/              Environment and database configuration
├─ database/
│  └─ sql/              Schema and seed SQL files
├─ public/
│  └─ assets/           CSS, JavaScript, and image assets
├─ hardware/            ESP32 Arduino firmware
├─ storage/             Runtime cache/log directories
└─ *.php                Thin page route files for XAMPP compatibility
```

The application follows a lightweight MVC pattern:

- Entry files in the project root and `api/` are thin route adapters.
- Controllers live in `app/Controllers`.
- Models live in `app/Models`.
- Shared views and layouts live in `app/Views`.
- Static web assets live in `public/assets`.

This keeps the project compatible with `http://localhost/SyncCare` on XAMPP while separating framework-like concerns into conventional folders.
