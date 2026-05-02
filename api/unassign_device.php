<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';

$user = requireRole(['admin']);
$data = getJsonInput();
$deviceId = (int)($data['device_id'] ?? 0);
if ($deviceId <= 0) {
    jsonResponse(['success' => false, 'message' => 'device_id is required'], 400);
}
$pdo->beginTransaction();
try {
    $pdo->prepare("UPDATE device_assignments SET status='inactive', unassigned_at=NOW() WHERE device_id=? AND status='active'")->execute([$deviceId]);
    $pdo->prepare("UPDATE devices SET status='unassigned', updated_at=CURRENT_TIMESTAMP WHERE id=?")->execute([$deviceId]);
    auditLog($pdo, (int)$user['id'], 'unassign device', "Unassigned device {$deviceId}");
    $pdo->commit();
} catch (Throwable $e) {
    $pdo->rollBack();
    jsonResponse(['success' => false, 'message' => 'Unable to unassign device'], 500);
}
jsonResponse(['success' => true, 'message' => 'Device unassigned']);
