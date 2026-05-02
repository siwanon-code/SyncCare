<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';

$user = requireRole(['admin', 'doctor', 'nurse']);
$data = getJsonInput();
$alertId = (int)($data['alert_id'] ?? 0);
$note = trim((string)($data['note'] ?? 'Alert escalated for clinical review'));
if ($alertId <= 0) {
    jsonResponse(['success' => false, 'message' => 'alert_id is required'], 400);
}

$stmt = $pdo->prepare('SELECT patient_id, device_id, message FROM alerts WHERE id = ? LIMIT 1');
$stmt->execute([$alertId]);
$alert = $stmt->fetch();
if (!$alert) {
    jsonResponse(['success' => false, 'message' => 'Alert not found'], 404);
}
if (!canEscalateAlert($pdo, $user, $alertId)) {
    jsonResponse(['success' => false, 'message' => 'Permission denied'], 403);
}
$update = $pdo->prepare("UPDATE alerts SET status = 'escalated', escalated_by = ?, escalated_at = NOW(), message = CONCAT(message, '\nEscalation note: ', ?) WHERE id = ?");
$update->execute([(int)$user['id'], $note, $alertId]);
auditLog($pdo, (int)$user['id'], 'escalate alert', "Escalated alert {$alertId}: {$note}");
jsonResponse(['success' => true, 'message' => 'Alert escalated']);
