<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';
$user = requireLogin();
$id = (int)($_GET['patient_id'] ?? $_GET['id'] ?? 0);
if ($id <= 0) jsonResponse(['success' => false, 'message' => 'patient_id is required'], 400);
denyIfCannotAccessPatient($pdo, $user, $id);
[$where, $params] = allowedPatientSql($user, 'p');
$stmt = $pdo->prepare("SELECT p.*, du.full_name AS doctor_name, nu.full_name AS nurse_name, uu.email AS patient_email
    FROM patients p
    LEFT JOIN users du ON du.id = p.doctor_id
    LEFT JOIN users nu ON nu.id = p.nurse_id
    LEFT JOIN users uu ON uu.id = p.user_id
    WHERE p.id = ? {$where} LIMIT 1");
$stmt->execute(array_merge([$id], $params));
$patient = $stmt->fetch();
if (!$patient) jsonResponse(['success' => false, 'message' => 'Permission denied'], 403);
$device = $pdo->prepare("SELECT d.* FROM devices d JOIN device_assignments da ON da.device_id = d.id AND da.status='active' WHERE da.patient_id = ? LIMIT 1");
$device->execute([$id]);
$latest = $pdo->prepare('SELECT * FROM vital_signs WHERE patient_id = ? AND is_valid = 1 ORDER BY recorded_at DESC LIMIT 1');
$latest->execute([$id]);
$alerts = $pdo->prepare('SELECT * FROM alerts WHERE patient_id = ? ORDER BY created_at DESC LIMIT 20');
$alerts->execute([$id]);
jsonResponse(['success' => true, 'patient' => $patient, 'device' => $device->fetch(), 'latest_vitals' => $latest->fetch(), 'alerts' => $alerts->fetchAll()]);
