from app.graph_builder import validate_vital_sign
from app.safety import CLINICAL_SAFETY_NOTICE, add_clinical_safety_notice, insufficient_evidence_response


def test_valid_vital_sign_passes():
    valid, reasons = validate_vital_sign({
        "heart_rate": 72,
        "spo2": 98,
        "temperature": 36.6,
        "battery_level": 80,
        "fall_detected": False,
        "motion_level": "low",
        "recorded_at": "2026-05-01T10:00:00",
    })
    assert valid
    assert reasons == []


def test_invalid_vital_sign_fails_with_reasons():
    valid, reasons = validate_vital_sign({
        "heart_rate": 10,
        "spo2": 105,
        "temperature": 20,
        "battery_level": 120,
        "fall_detected": "maybe",
        "motion_level": "fast",
        "recorded_at": "not-a-date",
    })
    assert not valid
    assert len(reasons) >= 6


def test_safety_notice_and_insufficient_response():
    answer = add_clinical_safety_notice("Review graph evidence.")
    assert CLINICAL_SAFETY_NOTICE in answer
    response = insufficient_evidence_response("Can we diagnose pneumonia?")
    assert response["insufficient_evidence"] is True
    assert "Insufficient evidence" in response["answer"]

