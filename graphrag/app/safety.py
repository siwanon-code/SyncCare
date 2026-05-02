from __future__ import annotations

import re
from collections.abc import Iterable
from typing import Any


CLINICAL_SAFETY_NOTICE = (
    "Clinical decision support only. Not a definitive diagnosis or treatment order."
)

SAFETY_FALLBACK = (
    "Insufficient evidence in the SyncCare Knowledge Graph to answer this question. "
    "Clinical staff should review the patient record, current vitals, and local protocol."
)

_STOP_WORDS = {
    "clinical",
    "decision",
    "support",
    "only",
    "definitive",
    "diagnosis",
    "treatment",
    "order",
    "syncare",
    "patient",
    "system",
    "evidence",
    "graph",
    "based",
    "because",
    "should",
    "review",
    "there",
    "their",
    "with",
    "from",
    "this",
    "that",
    "when",
    "what",
    "why",
    "answer",
    "insufficient",
}


def add_clinical_safety_notice(answer: str) -> str:
    if CLINICAL_SAFETY_NOTICE.lower() in answer.lower():
        return answer
    return f"{answer}\n\n{CLINICAL_SAFETY_NOTICE}"


def insufficient_evidence_response(question: str) -> dict[str, Any]:
    return {
        "mode": "graphrag",
        "answer": add_clinical_safety_notice(SAFETY_FALLBACK),
        "clinical_safety_notice": CLINICAL_SAFETY_NOTICE,
        "evidence": [],
        "confidence": 0.0,
        "insufficient_evidence": True,
        "question": question,
    }


def evidence_text(evidence: Iterable[dict[str, Any]] | Iterable[Any]) -> str:
    parts: list[str] = []
    for item in evidence:
        if isinstance(item, dict):
            parts.extend(str(fact) for fact in item.get("facts", []))
            parts.append(str(item.get("path", "")))
            raw = item.get("raw", [])
            parts.append(str(raw))
        else:
            parts.append(str(item))
    return " ".join(parts).lower()


def significant_tokens(text: str) -> set[str]:
    tokens = set(re.findall(r"[a-zA-Z][a-zA-Z0-9_]{3,}", text.lower()))
    return {token for token in tokens if token not in _STOP_WORDS}


def detect_unsupported_claims(answer: str, evidence: list[dict[str, Any]]) -> list[str]:
    """Simple safety guard for demo evaluation.

    It is intentionally conservative: clinical answers should be grounded in retrieved
    graph facts. The function flags significant answer tokens not present in evidence.
    """

    if not evidence:
        return sorted(significant_tokens(answer))
    supported = significant_tokens(evidence_text(evidence))
    unsupported = significant_tokens(answer) - supported - _STOP_WORDS
    return sorted(unsupported)

