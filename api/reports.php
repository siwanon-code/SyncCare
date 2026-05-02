<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';
$user = requireLogin();
$patientId = (int)($_GET['patient_id'] ?? 0);
$from = $_GET['from'] ?? date('Y-m-d', strtotime('-7 days'));
$to = $_GET['to'] ?? date('Y-m-d');
[$where, $params] = allowedPatientSql($user, 'p');
$patientSql = "SELECT id, full_name, patient_code FROM patients p WHERE 1=1 {$where} ORDER BY full_name";
$patients = $pdo->prepare($patientSql);
$patients->execute($params);
$patientRows = $patients->fetchAll();
if ($patientId <= 0 && $patientRows) $patientId = (int)$patientRows[0]['id'];
$history = [];
if ($patientId > 0) {
    denyIfCannotAccessPatient($pdo, $user, $patientId);
    if (!empty($_GET['export']) && in_array($user['role'], ['admin', 'doctor'], true)) {
        auditLog($pdo, (int)$user['id'], 'export report', "Exported report for patient {$patientId}");
    }
    $stmt = $pdo->prepare("SELECT v.* FROM vital_signs v JOIN patients p ON p.id=v.patient_id WHERE v.patient_id=? {$where} AND v.is_valid = 1 AND DATE(v.recorded_at) BETWEEN ? AND ? ORDER BY v.recorded_at ASC");
    $stmt->execute(array_merge([$patientId], $params, [$from, $to]));
    $history = $stmt->fetchAll();
}
jsonResponse(['success' => true, 'patients' => $patientRows, 'history' => $history]);
