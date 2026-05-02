<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';
$user = requireRole(['admin']);
$data = getJsonInput();
$deviceId = (int)($data['device_id'] ?? 0);
$patientId = (int)($data['patient_id'] ?? 0);
if ($deviceId <= 0 || $patientId <= 0) jsonResponse(['success' => false, 'message' => 'device_id and patient_id are required'], 400);
$pdo->beginTransaction();
try {
    $pdo->prepare("UPDATE device_assignments SET status='inactive', unassigned_at=NOW() WHERE status='active' AND (device_id=? OR patient_id=?)")->execute([$deviceId, $patientId]);
    $pdo->prepare("INSERT INTO device_assignments (device_id, patient_id, assigned_by) VALUES (?, ?, ?)")->execute([$deviceId, $patientId, (int)$user['id']]);
    $pdo->prepare("UPDATE devices d LEFT JOIN device_assignments da ON da.device_id=d.id AND da.status='active' SET d.status = IF(da.id IS NULL, 'unassigned', 'assigned'), d.updated_at=CURRENT_TIMESTAMP")->execute();
    auditLog($pdo, (int)$user['id'], 'assign device', "Assigned device {$deviceId} to patient {$patientId}");
    $pdo->commit();
} catch (Throwable $e) {
    $pdo->rollBack();
    jsonResponse(['success' => false, 'message' => 'Unable to assign device'], 500);
}
jsonResponse(['success' => true, 'message' => 'Device assigned successfully']);
