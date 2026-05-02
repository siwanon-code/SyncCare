<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Request;
use App\Core\Response;
use App\Models\AuditLog;

final class ClinicalController extends Controller
{
    public function updateRiskAssessment(): void
    {
        $user = Auth::requireRole(['doctor']);
        $data = Request::json();
        $patientId = (int)($data['patient_id'] ?? 0);
        $riskLevel = (string)($data['risk_level'] ?? '');
        $reason = trim((string)($data['reason'] ?? ''));

        if ($patientId <= 0 || !in_array($riskLevel, ['green', 'yellow', 'red'], true) || $reason === '') {
            Response::json(['success' => false, 'message' => 'patient_id, risk_level and reason are required'], 400);
        }

        Auth::requirePatientAccess($this->pdo, $user, $patientId);

        $this->pdo->beginTransaction();
        try {
            $stmt = $this->pdo->prepare('UPDATE patients SET risk_level = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?');
            $stmt->execute([$riskLevel, $patientId]);

            $note = $this->pdo->prepare("INSERT INTO patient_notes (patient_id, user_id, note_type, note_text) VALUES (?, ?, 'clinical', ?)");
            $note->execute([$patientId, (int)$user['id'], "Risk assessment updated to {$riskLevel}. Reason: {$reason}"]);

            (new AuditLog($this->pdo))->create((int)$user['id'], 'update risk assessment', "Updated risk assessment for patient {$patientId} to {$riskLevel}: {$reason}");
            $this->pdo->commit();
        } catch (\Throwable $e) {
            $this->pdo->rollBack();
            Response::json(['success' => false, 'message' => 'Unable to update risk assessment'], 500);
        }

        Response::json(['success' => true, 'message' => 'Risk assessment updated']);
    }
}
