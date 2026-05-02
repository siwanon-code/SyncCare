<?php
declare(strict_types=1);
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/helpers.php';

$user = requireLogin();
$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
if ($method === 'GET') {
    $patientId = (int)($_GET['patient_id'] ?? 0);
    if ($patientId <= 0) jsonResponse(['success' => false, 'message' => 'patient_id is required'], 400);
    requirePatientAccess($pdo, $user, $patientId);
    $sql = "SELECT pn.*, u.full_name, u.role FROM patient_notes pn JOIN users u ON u.id = pn.user_id WHERE pn.patient_id = ?";
    $params = [$patientId];
    if ($user['role'] === 'patient') {
        $sql .= " AND pn.note_type <> 'system'";
    }
    $sql .= ' ORDER BY pn.created_at DESC';
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    jsonResponse(['success' => true, 'notes' => $stmt->fetchAll()]);
}
if ($method !== 'POST') jsonResponse(['success' => false, 'message' => 'Method not allowed'], 405);
$user = requireRole(['admin', 'doctor', 'nurse']);
$data = getJsonInput();
$patientId = (int)($data['patient_id'] ?? 0);
$text = trim((string)($data['note_text'] ?? ''));
if ($patientId <= 0 || $text === '') jsonResponse(['success' => false, 'message' => 'patient_id and note_text are required'], 400);
if ($user['role'] !== 'admin') requirePatientAccess($pdo, $user, $patientId);
$noteType = match ($user['role']) {
    'nurse' => 'monitoring',
    'doctor' => 'clinical',
    'admin' => 'system',
    default => 'system',
};
$stmt = $pdo->prepare('INSERT INTO patient_notes (patient_id, user_id, note_type, note_text) VALUES (?, ?, ?, ?)');
$stmt->execute([$patientId, (int)$user['id'], $noteType, $text]);
auditLog($pdo, (int)$user['id'], $noteType === 'clinical' ? 'create clinical note' : ($noteType === 'monitoring' ? 'create monitoring note' : 'create system note'), "Created {$noteType} note for patient {$patientId}");
jsonResponse(['success' => true, 'message' => 'Note created']);
