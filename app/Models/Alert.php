<?php
declare(strict_types=1);

namespace App\Models;

use App\Core\Auth;

final class Alert extends BaseModel
{
    public function accessible(array $user, array $filters = []): array
    {
        [$where, $params] = Auth::patientWhere($user, 'p');
        $conditions = [$where];
        foreach (['status', 'severity'] as $field) {
            if (!empty($filters[$field])) {
                $conditions[] = "a.{$field} = ?";
                $params[] = $filters[$field];
            }
        }
        if (!empty($filters['patient_id'])) {
            Auth::requirePatientAccess($this->pdo, $user, (int)$filters['patient_id']);
            $conditions[] = 'a.patient_id = ?';
            $params[] = (int)$filters['patient_id'];
        }
        $sql = "SELECT a.*, p.full_name AS patient_name, d.mac_address
            FROM alerts a
            LEFT JOIN patients p ON p.id = a.patient_id
            LEFT JOIN devices d ON d.id = a.device_id
            WHERE " . implode(' AND ', $conditions) . " ORDER BY a.created_at DESC LIMIT 100";
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute($params);
        return $stmt->fetchAll();
    }
}
