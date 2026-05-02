<?php
declare(strict_types=1);

namespace App\Models;

use App\Core\Auth;

final class Patient extends BaseModel
{
    public function accessible(array $user): array
    {
        [$where, $params] = Auth::patientWhere($user, 'p');
        $stmt = $this->pdo->prepare("SELECT p.*, d.device_name, d.mac_address, d.battery_level, d.last_seen,
            v.heart_rate, v.spo2, v.temperature, v.fall_detected, v.motion_level, v.recorded_at,
            du.full_name AS doctor_name, nu.full_name AS nurse_name
            FROM patients p
            LEFT JOIN users du ON du.id = p.doctor_id
            LEFT JOIN users nu ON nu.id = p.nurse_id
            LEFT JOIN device_assignments da ON da.patient_id = p.id AND da.status = 'active'
            LEFT JOIN devices d ON d.id = da.device_id
            LEFT JOIN vital_signs v ON v.id = (SELECT id FROM vital_signs WHERE patient_id = p.id AND is_valid = 1 ORDER BY recorded_at DESC LIMIT 1)
            WHERE {$where}
            ORDER BY p.full_name");
        $stmt->execute($params);
        return $stmt->fetchAll();
    }
}
