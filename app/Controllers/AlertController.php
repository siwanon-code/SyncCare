<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Request;
use App\Core\Response;
use App\Models\Alert;
use App\Models\AuditLog;

final class AlertController extends Controller
{
    public function index(): void
    {
        $user = Auth::requireLogin();
        Response::json(['success' => true, 'alerts' => (new Alert($this->pdo))->accessible($user, $_GET)]);
    }

    public function resolve(): void
    {
        $user = Auth::requireRole(['admin', 'doctor', 'nurse']);
        $id = (int)(Request::json()['alert_id'] ?? 0);
        if ($id <= 0) {
            Response::json(['success' => false, 'message' => 'alert_id is required'], 400);
        }
        if (!$this->canResolveAlert($user, $id)) {
            Response::json(['success' => false, 'message' => 'Permission denied'], 403);
        }
        $stmt = $this->pdo->prepare("UPDATE alerts SET status='resolved', resolved_at=NOW(), resolved_by=? WHERE id=?");
        $stmt->execute([(int)$user['id'], $id]);
        (new AuditLog($this->pdo))->create((int)$user['id'], 'resolve alert', "Resolved alert {$id}");
        Response::json(['success' => true, 'message' => 'Alert resolved']);
    }

    private function canResolveAlert(array $user, int $alertId): bool
    {
        $stmt = $this->pdo->prepare('SELECT patient_id, alert_type FROM alerts WHERE id = ? LIMIT 1');
        $stmt->execute([$alertId]);
        $alert = $stmt->fetch();
        if (!$alert || ($user['role'] ?? '') === 'patient') {
            return false;
        }
        $type = (string)$alert['alert_type'];
        if ($user['role'] === 'admin') {
            return in_array($type, ['battery', 'connection', 'system'], true);
        }
        $patientId = $alert['patient_id'] !== null ? (int)$alert['patient_id'] : 0;
        if (!Auth::canAccessPatient($this->pdo, $user, $patientId)) {
            return false;
        }
        if ($user['role'] === 'nurse') {
            return in_array($type, ['battery', 'connection', 'system'], true);
        }
        return $user['role'] === 'doctor' && in_array($type, ['heart_rate', 'spo2', 'temperature', 'fall'], true);
    }
}
