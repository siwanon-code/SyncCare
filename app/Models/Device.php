<?php
declare(strict_types=1);

namespace App\Models;

use App\Core\Auth;

final class Device extends BaseModel
{
    public function accessible(array $user): array
    {
        [$where, $params] = Auth::patientWhere($user, 'p');
        $stmt = $this->pdo->prepare("SELECT d.*, p.id AS patient_id, p.full_name AS patient_name
            FROM devices d
            LEFT JOIN device_assignments da ON da.device_id = d.id AND da.status = 'active'
            LEFT JOIN patients p ON p.id = da.patient_id
            WHERE {$where}
            ORDER BY d.last_seen DESC, d.created_at DESC");
        $stmt->execute($params);
        return $stmt->fetchAll();
    }

    public function register(string $mac, string $name, string $firmware, string $connection): array
    {
        $stmt = $this->pdo->prepare("INSERT INTO devices (mac_address, device_name, firmware_version, connection_type, status, last_seen)
            VALUES (?, ?, ?, ?, 'unassigned', NOW())
            ON DUPLICATE KEY UPDATE device_name = VALUES(device_name), firmware_version = VALUES(firmware_version),
            connection_type = VALUES(connection_type), last_seen = NOW(), updated_at = CURRENT_TIMESTAMP");
        $stmt->execute([$mac, $name, $firmware, $connection]);
        $device = $this->pdo->prepare('SELECT * FROM devices WHERE mac_address = ? LIMIT 1');
        $device->execute([$mac]);
        return $device->fetch();
    }
}
