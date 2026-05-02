from __future__ import annotations

import re
from typing import Any

import pandas as pd

from .config import Settings, get_settings
from .mysql_client import MySQLClient, MySQLUnavailable
from .safety import CLINICAL_SAFETY_NOTICE, add_clinical_safety_notice


class VanillaRAG:
    def __init__(self, mysql_client: MySQLClient | None = None, settings: Settings | None = None) -> None:
        self.settings = settings or get_settings()
        self.mysql = mysql_client or MySQLClient(self.settings)

    def query(self, question: str, patient_code: str | None = None, top_k: int = 3) -> dict[str, Any]:
        chunks = self._load_chunks()
        scored = self._score(question, chunks)
        top = scored[:top_k]
        if not top:
            answer = (
                "No matching local document chunk was found. Vanilla RAG cannot verify this answer from text snippets."
            )
            return {
                "mode": "vanilla",
                "answer": add_clinical_safety_notice(answer),
                "clinical_safety_notice": CLINICAL_SAFETY_NOTICE,
                "evidence": [],
                "confidence": 0.0,
                "insufficient_evidence": True,
            }
        facts = [f"{row['title']}: {row['content'][:280]}" for row in top]
        answer = "Vanilla RAG matched local text snippets: " + " ".join(facts)
        return {
            "mode": "vanilla",
            "answer": add_clinical_safety_notice(answer),
            "clinical_safety_notice": CLINICAL_SAFETY_NOTICE,
            "evidence": [{
                "type": "text_chunks",
                "source": "MySQL ai_document_chunks or local CSV snippets",
                "path": "TextChunk",
                "facts": facts,
                "raw": top,
            }],
            "confidence": min(0.8, 0.2 + 0.1 * len(top)),
            "insufficient_evidence": False,
        }

    def _load_chunks(self) -> list[dict[str, Any]]:
        try:
            chunks = self.mysql.fetch_operational_dataset().get("chunks", [])
            if chunks:
                return [{"title": row["title"], "content": row["content"]} for row in chunks]
        except MySQLUnavailable:
            pass
        snippets: list[dict[str, str]] = [
            {
                "title": "SyncCare clinical safety policy",
                "content": "If there is insufficient graph evidence, SyncCare must answer insufficient evidence and provide clinical decision support only.",
            },
            {
                "title": "Remote patient monitoring",
                "content": "SyncCare records heart rate, SpO2, temperature, battery level, fall detection, motion level, alerts, and risk level.",
            },
        ]
        rules_path = self.settings.data_dir / "clinical_rules.csv"
        if rules_path.exists():
            rules = pd.read_csv(rules_path)
            for _, row in rules.iterrows():
                snippets.append({
                    "title": str(row["rule_id"]),
                    "content": (
                        f"{row['condition_type']} {row['operator']} {row['threshold']} triggers "
                        f"{row['alert_type']} with severity {row['severity']}. {row['recommendation']}"
                    ),
                })
        return snippets

    def _score(self, question: str, chunks: list[dict[str, Any]]) -> list[dict[str, Any]]:
        terms = set(re.findall(r"[a-zA-Z0-9_]+", question.lower()))
        stop = {"what", "when", "which", "should", "patient", "system", "the", "and", "why", "how"}
        terms -= stop
        scored: list[dict[str, Any]] = []
        for row in chunks:
            haystack = f"{row.get('title', '')} {row.get('content', '')}".lower()
            score = sum(1 for term in terms if term in haystack)
            if score:
                item = dict(row)
                item["score"] = score
                scored.append(item)
        scored.sort(key=lambda item: item["score"], reverse=True)
        return scored

