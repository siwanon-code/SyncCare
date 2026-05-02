from __future__ import annotations

from fastapi import FastAPI

from .config import get_settings
from .evaluator import Evaluator
from .graph_builder import GraphBuilder
from .graphrag_engine import GraphRAGEngine
from .neo4j_client import Neo4jClient
from .schemas import BuildGraphRequest, EvaluationResponse, QueryRequest, QueryResponse
from .vanilla_rag import VanillaRAG

app = FastAPI(title="SyncCare GraphRAG/CDSS API", version="1.0.0")


@app.get("/health")
def health() -> dict:
    settings = get_settings()
    client = Neo4jClient(settings)
    try:
        neo4j_status = client.health()
    finally:
        client.close()
    return {
        "service": "ok",
        "neo4j": neo4j_status,
        "safety_mode": settings.safety_mode,
        "llm_provider": settings.llm_provider,
    }


@app.post("/graph/build")
def build_graph(request: BuildGraphRequest) -> dict:
    builder = GraphBuilder(settings=get_settings())
    try:
        summary = builder.build(
            include_mysql=request.include_mysql,
            include_static_rules=request.include_static_rules,
        )
        return {"success": True, "summary": summary}
    finally:
        builder.close()


@app.post("/query", response_model=QueryResponse)
def query(request: QueryRequest) -> dict:
    engine = GraphRAGEngine(settings=get_settings())
    try:
        return engine.query(request.question, request.patient_code)
    finally:
        engine.close()


@app.post("/query/vanilla", response_model=QueryResponse)
def query_vanilla(request: QueryRequest) -> dict:
    return VanillaRAG(settings=get_settings()).query(request.question, request.patient_code)


@app.post("/evaluate", response_model=EvaluationResponse)
def evaluate() -> dict:
    return Evaluator(settings=get_settings()).run()

