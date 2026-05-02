<?php
declare(strict_types=1);

function scopedDashboardData(PDO $pdo, array $user, string $scopeColumn): array
{
    $where = "p.{$scopeColumn} = ?";
    $params = [(int)$user['id']];
    if ($scopeColumn === 'all') {
        $where = '1=1';
        $params = [];
    }

    $patients = $pdo->prepare("SELECT p.*, du.full_name AS doctor_name, nu.full_name AS nurse_name,
        d.id AS device_id, d.device_name, d.mac_address, d.battery_level, d.last_seen,
        v.heart_rate, v.spo2, v.temperature, v.fall_detected, v.motion_level, v.recorded_at
        FROM patients p
        LEFT JOIN users du ON du.id = p.doctor_id
        LEFT JOIN users nu ON nu.id = p.nurse_id
        LEFT JOIN device_assignments da ON da.patient_id = p.id AND da.status = 'active'
        LEFT JOIN devices d ON d.id = da.device_id
        LEFT JOIN vital_signs v ON v.id = (SELECT id FROM vital_signs WHERE patient_id = p.id AND is_valid = 1 ORDER BY recorded_at DESC LIMIT 1)
        WHERE {$where}
        ORDER BY p.risk_level DESC, p.full_name");
    $patients->execute($params);
    $patientRows = $patients->fetchAll();
    $patientIds = array_map(static fn($p) => (int)$p['id'], $patientRows);

    $alerts = [];
    $sessions = [];
    $trend = [];
    if ($patientIds) {
        $placeholders = implode(',', array_fill(0, count($patientIds), '?'));
        $alertStmt = $pdo->prepare("SELECT a.*, p.full_name AS patient_name FROM alerts a JOIN patients p ON p.id = a.patient_id WHERE a.patient_id IN ({$placeholders}) ORDER BY a.created_at DESC LIMIT 50");
        $alertStmt->execute($patientIds);
        $alerts = $alertStmt->fetchAll();

        $sessionStmt = $pdo->prepare("SELECT ts.*, p.full_name AS patient_name, u.full_name AS doctor_name FROM telemedicine_sessions ts JOIN patients p ON p.id = ts.patient_id LEFT JOIN users u ON u.id = ts.doctor_id WHERE ts.patient_id IN ({$placeholders}) ORDER BY ts.scheduled_at DESC LIMIT 20");
        $sessionStmt->execute($patientIds);
        $sessions = $sessionStmt->fetchAll();

        $trendStmt = $pdo->prepare("SELECT * FROM vital_signs WHERE patient_id = ? AND is_valid = 1 AND recorded_at >= DATE_SUB(NOW(), INTERVAL 1 HOUR) ORDER BY recorded_at ASC");
        $trendStmt->execute([$patientIds[0]]);
        $trend = $trendStmt->fetchAll();
    }

    $counts = [
        'patients' => count($patientRows),
        'green' => count(array_filter($patientRows, static fn($p) => $p['risk_level'] === 'green')),
        'yellow' => count(array_filter($patientRows, static fn($p) => $p['risk_level'] === 'yellow')),
        'red' => count(array_filter($patientRows, static fn($p) => $p['risk_level'] === 'red')),
        'open_alerts' => count(array_filter($alerts, static fn($a) => $a['status'] === 'open')),
    ];

    return [
        'patients' => $patientRows,
        'primary_patient' => $patientRows[0] ?? null,
        'latest_vitals' => $patientRows[0] ?? null,
        'trend' => $trend,
        'alerts' => $alerts,
        'telemedicine' => $sessions,
        'counts' => $counts,
    ];
}
