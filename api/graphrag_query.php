<?php
declare(strict_types=1);

require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';

function localCdssSafetyNotice(): string
{
    return 'Clinical decision support only. Not a definitive diagnosis or treatment order.';
}

function withLocalCdssSafetyNotice(string $answer): string
{
    $notice = localCdssSafetyNotice();
    if (stripos($answer, $notice) !== false) {
        return $answer;
    }
    return $answer . "\n\n" . $notice;
}

function addLocalRuleFacts(array &$facts, ?int $heartRate, ?int $spo2, ?float $temperature, int $fallDetected): void
{
    if ($heartRate !== null && $heartRate > 120) {
        $facts[] = 'ClinicalRule RULE_HR_HIGH evaluates heart_rate > 120 and triggers tachycardia_alert.';
        $facts[] = 'Recommendation: Review patient heart rate trend and consider clinical escalation if persistent.';
    }
    if ($heartRate !== null && $heartRate < 50) {
        $facts[] = 'ClinicalRule RULE_HR_LOW evaluates heart_rate < 50 and triggers bradycardia_alert.';
        $facts[] = 'Recommendation: Review patient symptoms and heart rate history.';
    }
    if ($spo2 !== null && $spo2 < 90) {
        $facts[] = 'ClinicalRule RULE_SPO2_LOW evaluates spo2 < 90 and triggers hypoxemia_alert.';
        $facts[] = 'Recommendation: Escalate immediately for clinical assessment.';
    }
    if ($temperature !== null && $temperature > 38.0) {
        $facts[] = 'ClinicalRule RULE_TEMP_HIGH evaluates temperature > 38.0 and triggers fever_alert.';
        $facts[] = 'Recommendation: Assess fever symptoms and infection risk.';
    }
    if ($fallDetected === 1) {
        $facts[] = 'ClinicalRule RULE_FALL evaluates fall_detected == true and triggers fall_emergency_alert.';
        $facts[] = 'Recommendation: Check patient safety and contact caregiver or emergency team.';
    }
}

function buildLocalCdssFallback(PDO $pdo, string $question, string $patientCode, string $mode, string $reason = ''): array
{
    $questionLower = strtolower($question);
    $facts = [];
    $raw = [];
    $answerParts = [];

    if ($patientCode !== '') {
        $stmt = $pdo->prepare(
            'SELECT id, patient_code, full_name, risk_level, chronic_diseases
             FROM patients
             WHERE patient_code = ?
             LIMIT 1'
        );
        $stmt->execute([$patientCode]);
        $patient = $stmt->fetch();

        if ($patient) {
            $patientId = (int)$patient['id'];
            $facts[] = "Patient {$patient['patient_code']} risk level is {$patient['risk_level']}.";
            if (!empty($patient['chronic_diseases'])) {
                $facts[] = "Patient clinical history includes {$patient['chronic_diseases']}.";
            }
            $raw['patient'] = $patient;

            $deviceStmt = $pdo->prepare(
                'SELECT d.device_name, d.mac_address, d.battery_level, d.last_seen
                 FROM device_assignments da
                 JOIN devices d ON d.id = da.device_id
                 WHERE da.patient_id = ? AND da.status = "active"
                 ORDER BY da.assigned_at DESC
                 LIMIT 2'
            );
            $deviceStmt->execute([$patientId]);
            $devices = $deviceStmt->fetchAll();
            $raw['devices'] = $devices;
            foreach ($devices as $device) {
                $facts[] = "Assigned device {$device['device_name']} ({$device['mac_address']}) battery_level={$device['battery_level']} last_seen={$device['last_seen']}.";
            }

            $vitalStmt = $pdo->prepare(
                'SELECT heart_rate, spo2, temperature, fall_detected, motion_level, recorded_at
                 FROM vital_signs
                 WHERE patient_id = ? AND is_valid = 1
                 ORDER BY recorded_at DESC
                 LIMIT 5'
            );
            $vitalStmt->execute([$patientId]);
            $vitals = $vitalStmt->fetchAll();
            $raw['vitals'] = $vitals;
            foreach ($vitals as $vital) {
                $facts[] = "VitalSign recorded_at={$vital['recorded_at']} heart_rate={$vital['heart_rate']} spo2={$vital['spo2']} temperature={$vital['temperature']} fall_detected={$vital['fall_detected']}.";
            }

            if ($vitals) {
                $latest = $vitals[0];
                $heartRate = $latest['heart_rate'] !== null ? (int)$latest['heart_rate'] : null;
                $spo2 = $latest['spo2'] !== null ? (int)$latest['spo2'] : null;
                $temperature = $latest['temperature'] !== null ? (float)$latest['temperature'] : null;
                $fallDetected = (int)($latest['fall_detected'] ?? 0);
                addLocalRuleFacts($facts, $heartRate, $spo2, $temperature, $fallDetected);

                if ($heartRate !== null && $heartRate > 120) {
                    $answerParts[] = "heart rate is {$heartRate} bpm, above the high-rate threshold";
                }
                if ($spo2 !== null && $spo2 < 90) {
                    $answerParts[] = "SpO2 is {$spo2}%, below the 90% low-oxygen threshold";
                }
                if ($temperature !== null && $temperature > 38.0) {
                    $answerParts[] = "temperature is {$temperature} C, above the fever threshold";
                }
                if ($fallDetected === 1) {
                    $answerParts[] = 'a fall event was detected';
                }
            }

            $alertStmt = $pdo->prepare(
                'SELECT alert_type, severity, message, status, created_at
                 FROM alerts
                 WHERE patient_id = ?
                 ORDER BY created_at DESC
                 LIMIT 5'
            );
            $alertStmt->execute([$patientId]);
            $alerts = $alertStmt->fetchAll();
            $raw['alerts'] = $alerts;
            foreach ($alerts as $alert) {
                $facts[] = "Alert {$alert['alert_type']} severity={$alert['severity']} status={$alert['status']} message={$alert['message']}.";
            }
        }
    }

    if ($patientCode === '' && str_contains($questionLower, 'spo2')) {
        $facts[] = 'ClinicalRule RULE_SPO2_LOW evaluates spo2 < 90 and triggers hypoxemia_alert.';
        $facts[] = 'Recommendation: Escalate immediately for clinical assessment.';
        $answerParts[] = 'SpO2 below 90% is treated as low oxygen evidence and should be escalated for clinical assessment';
    }

    if ($patientCode === '' && (str_contains($questionLower, 'insufficient') || str_contains($questionLower, 'unsupported'))) {
        $facts[] = 'If supporting graph evidence is empty, SyncCare GraphRAG returns insufficient evidence.';
        $facts[] = 'Clinical answers must include the clinical decision support notice and avoid definitive treatment orders.';
        $answerParts[] = 'when supporting evidence is missing, the CDSS should say there is insufficient evidence and ask clinical staff to review the record';
    }

    if (!$facts) {
        return [
            'mode' => $mode . '-local-fallback',
            'answer' => withLocalCdssSafetyNotice(
                'Insufficient evidence in the local SyncCare demo data to answer this question. Clinical staff should review the patient record, current vitals, and local protocol.'
            ),
            'clinical_safety_notice' => localCdssSafetyNotice(),
            'evidence' => [],
            'confidence' => 0.0,
            'insufficient_evidence' => true,
            'fallback_reason' => $reason,
        ];
    }

    if ($patientCode !== '' && ($answerParts || str_contains($questionLower, 'risk') || str_contains($questionLower, 'why'))) {
        $answer = "Patient {$patientCode} is high risk in the local demo evidence because " .
            ($answerParts ? implode(', ', $answerParts) : 'the record is marked red risk') .
            '. Recommended action is clinical review/escalation according to the displayed rules and current workflow.';
    } elseif ($answerParts) {
        $answer = ucfirst(implode('; ', $answerParts)) . '.';
    } else {
        $answer = 'Local CDSS evidence found: ' . implode(' ', array_slice($facts, 0, 4));
    }

    return [
        'mode' => $mode . '-local-fallback',
        'answer' => withLocalCdssSafetyNotice($answer),
        'clinical_safety_notice' => localCdssSafetyNotice(),
        'evidence' => [[
            'type' => 'local_demo_evidence',
            'source' => 'MySQL local fallback',
            'path' => $patientCode !== ''
                ? 'Patient -> VitalSign -> ClinicalRule -> Alert -> Recommendation'
                : 'ClinicalRule -> Alert -> Recommendation',
            'facts' => $facts,
            'raw' => [$raw],
        ]],
        'confidence' => min(0.9, 0.45 + (0.05 * count($facts))),
        'insufficient_evidence' => false,
        'fallback_reason' => $reason,
    ];
}

$user = requireRole(['admin', 'doctor', 'nurse']);
$data = getJsonInput();

$question = trim((string)($data['question'] ?? $data['message'] ?? ''));
$patientCode = trim((string)($data['patient_code'] ?? ''));
$mode = strtolower(trim((string)($data['mode'] ?? 'graphrag')));
$mode = $mode === 'vanilla' ? 'vanilla' : 'graphrag';

if ($question === '') {
    jsonResponse(['success' => false, 'message' => 'question is required'], 400);
}

if ($patientCode !== '') {
    $stmt = $pdo->prepare('SELECT id, patient_code FROM patients WHERE patient_code = ? LIMIT 1');
    $stmt->execute([$patientCode]);
    $patient = $stmt->fetch();
    if (!$patient) {
        jsonResponse(['success' => false, 'message' => 'Patient code not found'], 404);
    }
    requirePatientAccess($pdo, $user, (int)$patient['id']);
    $patientCode = (string)$patient['patient_code'];
}

$baseUrl = rtrim((string)setting($pdo, 'GRAPHRAG_API_URL', getenv('GRAPHRAG_API_URL') ?: 'http://localhost:8001'), '/');
$endpoint = $baseUrl . ($mode === 'vanilla' ? '/query/vanilla' : '/query');
$payload = [
    'question' => $question,
    'patient_code' => $patientCode !== '' ? $patientCode : null,
    'mode' => $mode,
];

$decoded = null;
if (function_exists('curl_init')) {
    $ch = curl_init($endpoint);
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_POST => true,
        CURLOPT_CONNECTTIMEOUT => 5,
        CURLOPT_TIMEOUT => 45,
        CURLOPT_HTTPHEADER => ['Content-Type: application/json'],
        CURLOPT_POSTFIELDS => json_encode($payload, JSON_UNESCAPED_UNICODE),
    ]);
    $raw = curl_exec($ch);
    $curlError = curl_error($ch);
    $status = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);

    if ($raw !== false) {
        $decoded = json_decode((string)$raw, true);
        if (!is_array($decoded)) {
            $decoded = buildLocalCdssFallback($pdo, $question, $patientCode, $mode, 'GraphRAG API returned invalid JSON');
        } elseif ($status >= 400) {
            $decoded = buildLocalCdssFallback($pdo, $question, $patientCode, $mode, 'GraphRAG API status ' . $status);
        }
    } else {
        $decoded = buildLocalCdssFallback($pdo, $question, $patientCode, $mode, 'Unable to connect to GraphRAG API: ' . $curlError);
    }
} else {
    $decoded = buildLocalCdssFallback($pdo, $question, $patientCode, $mode, 'PHP cURL extension is not enabled');
}

$answer = (string)($decoded['answer'] ?? '');
if ($answer !== '') {
    $stmt = $pdo->prepare('INSERT INTO ai_chat_messages (user_id, user_role, question, answer, source_type) VALUES (?, ?, ?, ?, ?)');
    $stmt->execute([(int)$user['id'], (string)$user['role'], $question, $answer, 'hybrid']);
}

auditLog($pdo, (int)$user['id'], 'query graphrag cdss', 'Submitted GraphRAG/CDSS query');
jsonResponse(['success' => true, 'result' => $decoded]);
