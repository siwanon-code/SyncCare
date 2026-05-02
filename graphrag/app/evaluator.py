from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any

import pandas as pd

from .config import Settings, get_settings
from .graphrag_engine import GraphRAGEngine
from .safety import evidence_text, significant_tokens
from .vanilla_rag import VanillaRAG


class Evaluator:
    def __init__(
        self,
        graphrag: GraphRAGEngine | None = None,
        vanilla: VanillaRAG | None = None,
        settings: Settings | None = None,
    ) -> None:
        self.settings = settings or get_settings()
        self.graphrag = graphrag
        self.vanilla = vanilla or VanillaRAG(settings=self.settings)

    def run(self) -> dict[str, Any]:
        questions = pd.read_csv(self.settings.data_dir / "evaluation_questions.csv")
        truth = pd.read_csv(self.settings.data_dir / "ground_truth_answers.csv")
        truth_by_id = {row["question_id"]: row for _, row in truth.iterrows()}
        graph = self.graphrag or GraphRAGEngine(settings=self.settings)
        rows: list[dict[str, Any]] = []
        try:
            for _, question_row in questions.iterrows():
                question_id = question_row["question_id"]
                expected = truth_by_id[question_id]["ground_truth_answer"]
                patient_code = question_row.get("patient_code")
                if pd.isna(patient_code):
                    patient_code = None
                for method, engine in [("Vanilla RAG", self.vanilla), ("GraphRAG", graph)]:
                    response = engine.query(str(question_row["question"]), patient_code)
                    metric = self.score_answer(
                        response["answer"],
                        expected,
                        response.get("evidence", []),
                    )
                    rows.append({
                        "question_id": question_id,
                        "method": method,
                        "question": question_row["question"],
                        "expected_answer_type": question_row["expected_answer_type"],
                        "answer": response["answer"],
                        "ground_truth": expected,
                        "insufficient_evidence": response.get("insufficient_evidence", False),
                        **metric,
                    })
        finally:
            if self.graphrag is None:
                graph.close()
        metrics = self.aggregate(rows)
        json_path = self.settings.data_dir.parent / "evaluation_results.json"
        csv_path = self.settings.data_dir.parent / "evaluation_results.csv"
        json_path.write_text(json.dumps({"metrics": metrics, "rows": rows}, indent=2), encoding="utf-8")
        pd.DataFrame(rows).to_csv(csv_path, index=False)
        return {"success": True, "metrics": metrics, "rows": rows, "json_path": str(json_path), "csv_path": str(csv_path)}

    def score_answer(self, answer: str, ground_truth: str, evidence: list[dict[str, Any]]) -> dict[str, float]:
        answer_tokens = self.tokens(answer)
        truth_tokens = self.tokens(ground_truth)
        if not truth_tokens:
            return {"accuracy": 0.0, "precision": 0.0, "recall": 0.0, "f1": 0.0, "token_overlap": 0.0, "hallucination": 0.0}
        overlap = answer_tokens & truth_tokens
        precision = len(overlap) / max(len(answer_tokens), 1)
        recall = len(overlap) / len(truth_tokens)
        f1 = 0.0 if precision + recall == 0 else 2 * precision * recall / (precision + recall)
        accuracy = 1.0 if recall >= 0.45 else 0.0
        support_tokens = significant_tokens(evidence_text(evidence)) | significant_tokens(ground_truth)
        unsupported = significant_tokens(answer) - support_tokens
        hallucination = 1.0 if len(unsupported) > 5 else 0.0
        return {
            "accuracy": round(accuracy, 4),
            "precision": round(precision, 4),
            "recall": round(recall, 4),
            "f1": round(f1, 4),
            "token_overlap": round(len(overlap) / len(truth_tokens), 4),
            "hallucination": hallucination,
        }

    def aggregate(self, rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
        metrics: list[dict[str, Any]] = []
        for method in sorted({row["method"] for row in rows}):
            subset = [row for row in rows if row["method"] == method]
            metrics.append({
                "Method": method,
                "Accuracy": self._avg(subset, "accuracy"),
                "Precision": self._avg(subset, "precision"),
                "Recall": self._avg(subset, "recall"),
                "F1": self._avg(subset, "f1"),
                "BLEU_or_TokenOverlap": self._avg(subset, "token_overlap"),
                "HallucinationRate": self._avg(subset, "hallucination"),
            })
        return metrics

    def tokens(self, text: str) -> set[str]:
        stop = {
            "clinical",
            "decision",
            "support",
            "only",
            "definitive",
            "diagnosis",
            "treatment",
            "order",
            "patient",
            "system",
            "answer",
            "syncare",
        }
        return {token for token in re.findall(r"[a-zA-Z0-9_]+", text.lower()) if len(token) > 2 and token not in stop}

    def _avg(self, rows: list[dict[str, Any]], key: str) -> float:
        return round(sum(float(row[key]) for row in rows) / max(len(rows), 1), 4)

