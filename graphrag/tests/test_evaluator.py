from app.evaluator import Evaluator


def test_score_answer_computes_overlap_metrics():
    evaluator = Evaluator(graphrag=None)
    metrics = evaluator.score_answer(
        "SpO2 below 90 triggers hypoxemia_alert.",
        "SpO2 below 90 triggers hypoxemia_alert critical severity.",
        [{"facts": ["SpO2 below 90 triggers hypoxemia_alert critical severity."]}],
    )
    assert metrics["recall"] > 0.5
    assert metrics["f1"] > 0.5
    assert metrics["hallucination"] == 0.0

