<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';

$user = requireRole(['doctor']);
$data = getJsonInput();
$vitalId = (int)($data['vital_id'] ?? 0);
$reason = trim((string)($data['invalid_reason'] ?? 'Marked invalid by authorized user'));

if ($vitalId <= 0) {
    jsonResponse(['success' => false, 'message' => 'vital_id is required'], 400);
}

$stmt = $pdo->prepare('SELECT id, patient_id FROM vital_signs WHERE id = ? LIMIT 1');
$stmt->execute([$vitalId]);
$vital = $stmt->fetch();
if (!$vital) {
    jsonResponse(['success' => false, 'message' => 'Vital record not found'], 404);
}
$patientId = $vital['patient_id'] !== null ? (int)$vital['patient_id'] : 0;
denyIfCannotAccessPatient($pdo, $user, $patientId);

$update = $pdo->prepare('UPDATE vital_signs SET is_valid = 0, invalid_reason = ?, marked_invalid_by = ?, marked_invalid_at = NOW() WHERE id = ?');
$update->execute([$reason, (int)$user['id'], $vitalId]);
auditLog($pdo, (int)$user['id'], 'mark vital invalid', "Marked vital {$vitalId} invalid: {$reason}");
jsonResponse(['success' => true, 'message' => 'Vital record marked invalid']);
