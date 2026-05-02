# BPMN Process: Abnormal Vital Sign Alert and CDSS Recommendation

## Process Description

Start event: Vital sign received.

1. Task: Receive device payload through PHP API.
2. Task: Validate vital data.
3. Gateway: Is data valid?
4. If invalid: log invalid reason and end process.
5. If valid: save vital sign to MySQL.
6. Task: Update device last-seen and battery state.
7. Task: Classify patient risk.
8. Task: Export/update Knowledge Graph triplets.
9. Gateway: Abnormal vital?
10. Rules:
    - HR > 120 -> tachycardia alert.
    - HR < 50 -> bradycardia alert.
    - SpO2 < 90 -> hypoxemia alert.
    - Temperature > 38.0 -> fever alert.
    - fall_detected = true -> fall emergency alert.
11. If abnormal: create alert.
12. Task: Query GraphRAG evidence.
13. Gateway: Critical severity?
14. If critical: notify nurse, doctor, and caregiver/emergency workflow as configured.
15. If non-critical: notify nurse/doctor queue.
16. Task: Staff reviews GraphRAG recommendation.
17. End event: alert acknowledged, escalated, resolved, or telemedicine session started.

## Text BPMN Diagram

```text
(Start) Vital sign received
  -> [Validate vital data]
  -> <Gateway: valid?>
      -> No -> [Log invalid reason] -> (End)
      -> Yes -> [Save to MySQL]
              -> [Export to Knowledge Graph]
              -> <Gateway: abnormal vital?>
                  -> No -> (End)
                  -> Yes -> [Create alert]
                          -> [Query GraphRAG evidence]
                          -> <Gateway: critical severity?>
                              -> Yes -> [Notify nurse/doctor/caregiver]
                              -> No -> [Queue clinical review]
                          -> [Staff reviews recommendation]
                          -> (End)
```

