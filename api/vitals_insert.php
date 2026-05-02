<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';

requireDeviceKey($pdo);
$data = getJsonInput();

function numericVitalField(array $data, string $key, float $min, float $max, bool $integer = false): int|float|null
{
    if (!array_key_exists($key, $data) || $data[$key] === '') {
        return null;
    }
    if (!is_numeric($data[$key])) {
        jsonResponse(['success' => false, 'message' => "{$key} must be numeric"], 422);
    }
    $value = (float)$data[$key];
    if ($value < $min || $value > $max) {
        jsonResponse(['success' => false, 'message' => "{$key} must be between {$min} and {$max}"], 422);
    }
    if ($integer && floor($value) != $value) {
        jsonResponse(['success' => false, 'message' => "{$key} must be an integer"], 422);
    }
    return $integer ? (int)$value : $value;
}

function booleanVitalField(array $data, string $key): int
{
    if (!array_key_exists($key, $data)) {
        return 0;
    }
    $value = $data[$key];
    if (is_bool($value)) {
        return $value ? 1 : 0;
    }
    $text = strtolower(trim((string)$value));
    if (in_array($text, ['1', 'true'], true)) {
        return 1;
    }
    if (in_array($text, ['0', 'false'], true)) {
        return 0;
    }
    jsonResponse(['success' => false, 'message' => "{$key} must be boolean"], 422);
}

$mac = strtoupper(trim((string)($data['mac_address'] ?? '')));
$heartRate = numericVitalField($data, 'heart_rate', 30, 220, true);
$spo2 = numericVitalField($data, 'spo2', 0, 100);
$spo2 = $spo2 === null ? null : (int)round((float)$spo2);
$temperature = numericVitalField($data, 'temperature', 30.0, 45.0);
$battery = numericVitalField($data, 'battery_level', 0, 100);
$battery = $battery === null ? null : (int)round((float)$battery);
$fall = booleanVitalField($data, 'fall_detected');
$motion = (string)($data['motion_level'] ?? 'low');
$recordedAt = null;

if ($mac === '') {
    jsonResponse(['success' => false, 'message' => 'mac_address is required'], 400);
}
if (!in_array($motion, ['none', 'low', 'medium', 'high'], true)) {
    jsonResponse(['success' => false, 'message' => 'motion_level must be none, low, medium or high'], 422);
}
if ($heartRate === null || $spo2 === null || $temperature === null || $battery === null) {
    jsonResponse(['success' => false, 'message' => 'heart_rate, spo2, temperature and battery_level are required'], 400);
}
if (!empty($data['recorded_at'])) {
    $timestamp = strtotime((string)$data['recorded_at']);
    if ($timestamp === false) {
        jsonResponse(['success' => false, 'message' => 'recorded_at must be a valid datetime'], 422);
    }
    $recordedAt = date('Y-m-d H:i:s', $timestamp);
}

$stmt = $pdo->prepare('SELECT * FROM devices WHERE mac_address = ? LIMIT 1');
$stmt->execute([$mac]);
$device = $stmt->fetch();
if (!$device) {
    jsonResponse(['success' => false, 'message' => 'Device is not registered'], 404);
}

$assign = $pdo->prepare("SELECT patient_id FROM device_assignments WHERE device_id = ? AND status = 'active' ORDER BY assigned_at DESC LIMIT 1");
$assign->execute([(int)$device['id']]);
$assignment = $assign->fetch();
$patientId = $assignment ? (int)$assignment['patient_id'] : null;
$risk = calculateRisk($heartRate, $spo2, $temperature, $fall, $battery);

$pdo->beginTransaction();
try {
    if ($recordedAt !== null) {
        $insert = $pdo->prepare(
            'INSERT INTO vital_signs (device_id, patient_id, heart_rate, spo2, temperature, battery_level, fall_detected, motion_level, connection_status, recorded_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'
        );
        $insert->execute([(int)$device['id'], $patientId, $heartRate, $spo2, $temperature, $battery, $fall, $motion, 'connected', $recordedAt]);
    } else {
        $insert = $pdo->prepare(
            'INSERT INTO vital_signs (device_id, patient_id, heart_rate, spo2, temperature, battery_level, fall_detected, motion_level, connection_status)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)'
        );
        $insert->execute([(int)$device['id'], $patientId, $heartRate, $spo2, $temperature, $battery, $fall, $motion, 'connected']);
    }

    $updateDevice = $pdo->prepare('UPDATE devices SET battery_level = ?, last_seen = NOW(), updated_at = CURRENT_TIMESTAMP WHERE id = ?');
    $updateDevice->execute([$battery, (int)$device['id']]);

    if ($patientId !== null) {
        $updatePatient = $pdo->prepare('UPDATE patients SET risk_level = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?');
        $updatePatient->execute([$risk, $patientId]);
        foreach (buildAlertMessages($heartRate, $spo2, $temperature, $fall, $battery) as $alert) {
            [$type, $severity, $message] = $alert;
            $alertStmt = $pdo->prepare('INSERT INTO alerts (patient_id, device_id, alert_type, severity, message) VALUES (?, ?, ?, ?, ?)');
            $alertStmt->execute([$patientId, (int)$device['id'], $type, $severity, $message]);
        }
    }
    $pdo->commit();
} catch (Throwable $e) {
    $pdo->rollBack();
    jsonResponse(['success' => false, 'message' => 'Unable to save vitals'], 500);
}

jsonResponse(['success' => true, 'message' => 'Vitals saved successfully', 'risk_level' => $risk]);
