<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';
$user = requireLogin();
$patientId = (int)($_GET['patient_id'] ?? 0);
if ($patientId <= 0) jsonResponse(['success' => false, 'message' => 'patient_id is required'], 400);
denyIfCannotAccessPatient($pdo, $user, $patientId);
[$where, $params] = allowedPatientSql($user, 'p');
$stmt = $pdo->prepare("SELECT v.* FROM vital_signs v JOIN patients p ON p.id=v.patient_id WHERE p.id=? {$where} AND v.is_valid = 1 ORDER BY v.recorded_at DESC LIMIT 1");
$stmt->execute(array_merge([$patientId], $params));
jsonResponse(['success' => true, 'vitals' => $stmt->fetch()]);
