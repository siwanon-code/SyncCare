<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';

$user = requireRole(['admin', 'doctor', 'nurse']);
$data = getJsonInput();
$alertId = (int)($data['alert_id'] ?? 0);
if ($alertId <= 0) {
    jsonResponse(['success' => false, 'message' => 'alert_id is required'], 400);
}

$stmt = $pdo->prepare('SELECT patient_id FROM alerts WHERE id = ? LIMIT 1');
$stmt->execute([$alertId]);
$alert = $stmt->fetch();
if (!$alert) {
    jsonResponse(['success' => false, 'message' => 'Alert not found'], 404);
}
if (!canAcknowledgeAlert($pdo, $user, $alertId)) {
    jsonResponse(['success' => false, 'message' => 'Permission denied'], 403);
}

$update = $pdo->prepare("UPDATE alerts SET status = 'acknowledged', acknowledged_by = ?, acknowledged_at = NOW() WHERE id = ?");
$update->execute([(int)$user['id'], $alertId]);
auditLog($pdo, (int)$user['id'], 'acknowledge alert', "Acknowledged alert {$alertId}");
jsonResponse(['success' => true, 'message' => 'Alert acknowledged']);
