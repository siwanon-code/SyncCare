<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';
$user = requireLogin();
$patientId = (int)($_GET['patient_id'] ?? 0);
$range = (string)($_GET['range'] ?? '1h');
$map = ['1h' => '1 HOUR', '6h' => '6 HOUR', '24h' => '24 HOUR', '7d' => '7 DAY'];
if ($patientId <= 0) jsonResponse(['success' => false, 'message' => 'patient_id is required'], 400);
if (!isset($map[$range])) $range = '1h';
denyIfCannotAccessPatient($pdo, $user, $patientId);
[$where, $params] = allowedPatientSql($user, 'p');
$stmt = $pdo->prepare("SELECT v.* FROM vital_signs v JOIN patients p ON p.id=v.patient_id
    WHERE v.patient_id=? {$where} AND v.is_valid = 1 AND v.recorded_at >= DATE_SUB(NOW(), INTERVAL {$map[$range]})
    ORDER BY v.recorded_at ASC");
$stmt->execute(array_merge([$patientId], $params));
jsonResponse(['success' => true, 'history' => $stmt->fetchAll(), 'range' => $range]);
