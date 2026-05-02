<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';
$user = requireLogin();
$patientId = (int)($_GET['patient_id'] ?? 0);
[$where, $params] = allowedPatientSql($user, 'p');
if ($patientId > 0) {
    denyIfCannotAccessPatient($pdo, $user, $patientId);
}
if ($patientId <= 0) {
    $stmt = $pdo->prepare("SELECT p.id FROM patients p WHERE 1=1 {$where} ORDER BY p.id LIMIT 1");
    $stmt->execute($params);
    $row = $stmt->fetch();
    $patientId = $row ? (int)$row['id'] : 0;
}
if ($patientId <= 0) jsonResponse(['success' => true, 'patient' => null, 'message' => 'No patient available']);
$stmt = $pdo->prepare("SELECT p.*, du.full_name AS doctor_name, nu.full_name AS nurse_name
    FROM patients p
    LEFT JOIN users du ON du.id = p.doctor_id
    LEFT JOIN users nu ON nu.id = p.nurse_id
    WHERE p.id=? {$where} LIMIT 1");
$stmt->execute(array_merge([$patientId], $params));
$patient = $stmt->fetch();
if (!$patient) jsonResponse(['success' => false, 'message' => 'Permission denied'], 403);
$deviceStmt = $pdo->prepare("SELECT d.* FROM devices d JOIN device_assignments da ON da.device_id=d.id AND da.status='active' WHERE da.patient_id=? LIMIT 1");
$deviceStmt->execute([$patientId]);
$latestStmt = $pdo->prepare('SELECT * FROM vital_signs WHERE patient_id=? AND is_valid = 1 ORDER BY recorded_at DESC LIMIT 1');
$latestStmt->execute([$patientId]);
$trend = $pdo->prepare("SELECT * FROM vital_signs WHERE patient_id=? AND is_valid = 1 AND recorded_at >= DATE_SUB(NOW(), INTERVAL 1 HOUR) ORDER BY recorded_at ASC");
$trend->execute([$patientId]);
$alerts = $pdo->prepare("SELECT * FROM alerts WHERE patient_id=? AND status='open' ORDER BY created_at DESC LIMIT 10");
$alerts->execute([$patientId]);
$log = $pdo->prepare('SELECT * FROM vital_signs WHERE patient_id=? AND is_valid = 1 ORDER BY recorded_at DESC LIMIT 10');
$log->execute([$patientId]);
$session = $pdo->prepare("SELECT ts.*, u.full_name AS doctor_name FROM telemedicine_sessions ts LEFT JOIN users u ON u.id=ts.doctor_id WHERE ts.patient_id=? ORDER BY scheduled_at DESC LIMIT 1");
$session->execute([$patientId]);
jsonResponse([
    'success' => true,
    'patient' => $patient,
    'device' => $deviceStmt->fetch(),
    'latest_vitals' => $latestStmt->fetch(),
    'risk_status' => ['level' => $patient['risk_level'], 'label' => riskLabel($patient['risk_level'])],
    'trend' => $trend->fetchAll(),
    'alerts' => $alerts->fetchAll(),
    'recent_log' => $log->fetchAll(),
    'telemedicine' => $session->fetch(),
]);
