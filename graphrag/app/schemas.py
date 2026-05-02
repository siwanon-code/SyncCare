from __future__ import annotations

from typing import Any, Literal

from pydantic import BaseModel, Field


class BuildGraphRequest(BaseModel):
    include_mysql: bool = True
    include_static_rules: bool = True


class QueryRequest(BaseModel):
    question: str = Field(..., min_length=1)
    patient_code: str | None = None
    mode: Literal["graphrag", "vanilla"] = "graphrag"


class EvidenceItem(BaseModel):
    type: str
    source: str
    path: str
    facts: list[str] = Field(default_factory=list)
    raw: list[dict[str, Any]] = Field(default_factory=list)


class QueryResponse(BaseModel):
    mode: str
    answer: str
    clinical_safety_notice: str
    evidence: list[EvidenceItem] = Field(default_factory=list)
    confidence: float = 0.0
    insufficient_evidence: bool = False


class EvaluationResponse(BaseModel):
    success: bool
    metrics: list[dict[str, Any]]
    rows: list[dict[str, Any]]
    json_path: str
    csv_path: str

