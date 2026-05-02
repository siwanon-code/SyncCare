from __future__ import annotations

import json
import urllib.request
from typing import Any

from .config import Settings, get_settings
from .neo4j_client import Neo4jClient
from .retriever import GraphRetriever
from .safety import CLINICAL_SAFETY_NOTICE, add_clinical_safety_notice, insufficient_evidence_response


class GraphRAGEngine:
    def __init__(self, neo4j_client: Neo4jClient | None = None, settings: Settings | None = None) -> None:
        self.settings = settings or get_settings()
        self.neo4j = neo4j_client or Neo4jClient(self.settings)
        self.retriever = GraphRetriever(self.neo4j)

    def close(self) -> None:
        self.neo4j.close()

    def query(self, question: str, patient_code: str | None = None) -> dict[str, Any]:
        evidence = self.retriever.retrieve(question, patient_code)
        if not evidence or not any(item.get("facts") for item in evidence):
            return insufficient_evidence_response(question)
        answer = self._provider_answer(question, evidence) or self._deterministic_answer(question, patient_code, evidence)
        confidence = min(0.95, 0.35 + 0.08 * sum(len(item.get("facts", [])) for item in evidence))
        return {
            "mode": "graphrag",
            "answer": add_clinical_safety_notice(answer),
            "clinical_safety_notice": CLINICAL_SAFETY_NOTICE,
            "evidence": evidence,
            "confidence": round(confidence, 2),
            "insufficient_evidence": False,
        }

    def _deterministic_answer(self, question: str, patient_code: str | None, evidence: list[dict[str, Any]]) -> str:
        facts = [fact for item in evidence for fact in item.get("facts", [])]
        question_l = question.lower()
        if patient_code and "device" in question_l:
            device_facts = [fact for fact in facts if "assigned device" in fact.lower()]
            return "Graph evidence shows: " + " ".join(device_facts or facts[:2])
        if patient_code and any(term in question_l for term in ["latest", "vital", "evidence"]):
            vital_facts = [fact for fact in facts if fact.startswith("VitalSign")]
            return "Latest vital-sign evidence from the graph: " + " ".join(vital_facts[:3])
        if patient_code and any(term in question_l for term in ["why", "risk", "high"]):
            risk_facts = [
                fact for fact in facts
                if any(term in fact.lower() for term in ["risk level", "clinicalrule", "vitalsign", "alert", "recommendation"])
            ]
            return f"Patient {patient_code} is explained by graph evidence: " + " ".join(risk_facts[:8])
        if any(term in question_l for term in ["insufficient", "unsupported"]):
            return "SyncCare GraphRAG must answer insufficient evidence when graph evidence is empty or does not support the requested claim."
        return "Graph evidence found: " + " ".join(facts[:8])

    def _provider_answer(self, question: str, evidence: list[dict[str, Any]]) -> str | None:
        if self.settings.llm_provider == "mock" or not self.settings.llm_api_key:
            return None
        facts = "\n".join(f"- {fact}" for item in evidence for fact in item.get("facts", []))
        prompt = (
            "You are SyncCare GraphRAG CDSS. Answer only using the provided evidence. "
            "Do not provide definitive treatment orders. If evidence is insufficient, say insufficient evidence.\n\n"
            f"Evidence:\n{facts}\n\nQuestion: {question}"
        )
        payload = json.dumps({
            "model": self.settings.llm_model or "gpt-4o-mini",
            "messages": [
                {"role": "system", "content": "Clinical decision support only; evidence-grounded answers only."},
                {"role": "user", "content": prompt},
            ],
            "temperature": 0.1,
            "max_tokens": 350,
        }).encode("utf-8")
        request = urllib.request.Request(
            self.settings.llm_api_base,
            data=payload,
            headers={
                "Authorization": f"Bearer {self.settings.llm_api_key}",
                "Content-Type": "application/json",
            },
            method="POST",
        )
        try:
            with urllib.request.urlopen(request, timeout=30) as response:  # noqa: S310 - configured by deployment env
                decoded = json.loads(response.read().decode("utf-8"))
        except Exception:
            return None
        choices = decoded.get("choices") or []
        if not choices:
            return None
        return choices[0].get("message", {}).get("content")
