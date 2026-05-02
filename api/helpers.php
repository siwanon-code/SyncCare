<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/bootstrap.php';

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

function jsonResponse(array $payload, int $status = 200): void
{
    App\Core\Response::json($payload, $status);
}

function getJsonInput(): array
{
    return App\Core\Request::json();
}

function e(?string $value): string
{
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}

function currentUser(): ?array
{
    return App\Core\Auth::currentUser();
}

function setting(PDO $pdo, string $key, ?string $fallback = null): ?string
{
    $stmt = $pdo->prepare('SELECT setting_value FROM settings WHERE setting_key = ? LIMIT 1');
    $stmt->execute([$key]);
    $row = $stmt->fetch();
    return $row ? $row['setting_value'] : $fallback;
}

function requireDeviceKey(PDO $pdo): void
{
    $headers = function_exists('getallheaders') ? getallheaders() : [];
    $provided = '';
    foreach ($headers as $name => $value) {
        if (strtolower($name) === 'x-device-key') {
            $provided = trim((string)$value);
            break;
        }
    }
    $expected = setting($pdo, 'DEVICE_API_KEY', 'synccare-device-key-2026');
    if ($provided === '' || !hash_equals((string)$expected, $provided)) {
        jsonResponse(['success' => false, 'message' => 'Unauthorized device key'], 401);
    }
}

function requireLogin(?array $roles = null): array
{
    return $roles === null ? App\Core\Auth::requireLogin() : App\Core\Auth::requireRole($roles);
}

function requireRole(array|string $roles): array
{
    $roleList = is_array($roles) ? $roles : [$roles];
    return requireLogin($roleList);
}

function pageRequireLogin(?array $roles = null): array
{
    return App\Core\Auth::pageRequireLogin($roles);
}

function pageRequireRole(array|string $roles): array
{
    $roleList = is_array($roles) ? $roles : [$roles];
    return pageRequireLogin($roleList);
}

function canAccessPatient(PDO $pdo, array $user, int $patientId): bool
{
    return App\Core\Auth::canAccessPatient($pdo, $user, $patientId);
}

function denyIfCannotAccessPatient(PDO $pdo, array $user, int $patientId): void
{
    if (!canAccessPatient($pdo, $user, $patientId)) {
        jsonResponse(['success' => false, 'message' => 'Permission denied'], 403);
    }
}

function requirePatientAccess(PDO $pdo, array $user, int $patientId): void
{
    denyIfCannotAccessPatient($pdo, $user, $patientId);
}

function getAccessiblePatientWhereClause(array $user, string $alias = 'p'): array
{
    return App\Core\Auth::patientWhere($user, $alias);
}

function canManageDevice(array $user): bool
{
    return ($user['role'] ?? '') === 'admin';
}

function canResolveAlert(PDO $pdo, array $user, int $alertId): bool
{
    if ($alertId <= 0 || !in_array($user['role'], ['admin', 'doctor', 'nurse'], true)) {
        return false;
    }
    $stmt = $pdo->prepare('SELECT patient_id, alert_type FROM alerts WHERE id = ? LIMIT 1');
    $stmt->execute([$alertId]);
    $alert = $stmt->fetch();
    if (!$alert) {
        return false;
    }

    $type = (string)$alert['alert_type'];
    $patientId = $alert['patient_id'] !== null ? (int)$alert['patient_id'] : 0;
    $systemTypes = ['battery', 'connection', 'system'];
    $medicalTypes = ['heart_rate', 'spo2', 'temperature', 'fall'];

    if ($user['role'] === 'admin') {
        return in_array($type, $systemTypes, true);
    }
    if ($patientId <= 0 || !canAccessPatient($pdo, $user, $patientId)) {
        return false;
    }
    if ($user['role'] === 'nurse') {
        return in_array($type, $systemTypes, true);
    }
    if ($user['role'] === 'doctor') {
        return in_array($type, $medicalTypes, true);
    }
    return false;
}

function canAcknowledgeAlert(PDO $pdo, array $user, int $alertId): bool
{
    if ($alertId <= 0 || !in_array($user['role'], ['admin', 'doctor', 'nurse'], true)) {
        return false;
    }
    $stmt = $pdo->prepare('SELECT patient_id, alert_type FROM alerts WHERE id = ? LIMIT 1');
    $stmt->execute([$alertId]);
    $alert = $stmt->fetch();
    if (!$alert) {
        return false;
    }
    $systemTypes = ['battery', 'connection', 'system'];
    $patientId = $alert['patient_id'] !== null ? (int)$alert['patient_id'] : 0;
    if ($user['role'] === 'admin') {
        return in_array((string)$alert['alert_type'], $systemTypes, true);
    }
    return $patientId > 0 && canAccessPatient($pdo, $user, $patientId);
}

function canEscalateAlert(PDO $pdo, array $user, int $alertId): bool
{
    if ($alertId <= 0 || !in_array($user['role'], ['admin', 'doctor', 'nurse'], true)) {
        return false;
    }
    $stmt = $pdo->prepare('SELECT patient_id, alert_type FROM alerts WHERE id = ? LIMIT 1');
    $stmt->execute([$alertId]);
    $alert = $stmt->fetch();
    if (!$alert) {
        return false;
    }
    $patientId = $alert['patient_id'] !== null ? (int)$alert['patient_id'] : 0;
    if ($user['role'] === 'admin') {
        return in_array((string)$alert['alert_type'], ['system', 'battery', 'connection'], true);
    }
    return $patientId > 0 && canAccessPatient($pdo, $user, $patientId);
}

function calculateRisk(?int $heartRate, ?int $spo2, ?float $temperature, int $fallDetected, ?int $batteryLevel): string
{
    $risk = 'green';
    if (($heartRate !== null && ($heartRate < 50 || $heartRate > 120)) ||
        ($spo2 !== null && $spo2 < 90) ||
        ($temperature !== null && $temperature > 38.0) ||
        $fallDetected === 1 ||
        ($batteryLevel !== null && $batteryLevel < 10)) {
        return 'red';
    }
    if (($heartRate !== null && (($heartRate >= 50 && $heartRate <= 59) || ($heartRate >= 101 && $heartRate <= 120))) ||
        ($spo2 !== null && $spo2 >= 90 && $spo2 <= 94) ||
        ($temperature !== null && $temperature >= 37.6 && $temperature <= 38.0) ||
        ($batteryLevel !== null && $batteryLevel >= 10 && $batteryLevel <= 19)) {
        $risk = 'yellow';
    }
    return $risk;
}

function riskLabel(string $risk): string
{
    return ['green' => 'Low Risk', 'yellow' => 'Moderate Risk', 'red' => 'High Risk'][$risk] ?? 'Unknown';
}

function buildAlertMessages(?int $heartRate, ?int $spo2, ?float $temperature, int $fallDetected, ?int $batteryLevel): array
{
    $alerts = [];
    if ($heartRate !== null && ($heartRate < 50 || $heartRate > 120)) {
        $alerts[] = ['heart_rate', 'red', "Critical heart rate detected: {$heartRate} bpm"];
    } elseif ($heartRate !== null && (($heartRate >= 50 && $heartRate <= 59) || ($heartRate >= 101 && $heartRate <= 120))) {
        $alerts[] = ['heart_rate', 'yellow', "Heart rate requires attention: {$heartRate} bpm"];
    }
    if ($spo2 !== null && $spo2 < 90) {
        $alerts[] = ['spo2', 'red', "Critical SpO2 detected: {$spo2}%"];
    } elseif ($spo2 !== null && $spo2 >= 90 && $spo2 <= 94) {
        $alerts[] = ['spo2', 'yellow', "SpO2 is below normal: {$spo2}%"];
    }
    if ($temperature !== null && $temperature > 38.0) {
        $alerts[] = ['temperature', 'red', "High temperature detected: {$temperature} C"];
    } elseif ($temperature !== null && $temperature >= 37.6 && $temperature <= 38.0) {
        $alerts[] = ['temperature', 'yellow', "Temperature is elevated: {$temperature} C"];
    }
    if ($fallDetected === 1) {
        $alerts[] = ['fall', 'red', 'Fall detected by smart watch'];
    }
    if ($batteryLevel !== null && $batteryLevel < 10) {
        $alerts[] = ['battery', 'red', "Device battery critical: {$batteryLevel}%"];
    } elseif ($batteryLevel !== null && $batteryLevel >= 10 && $batteryLevel <= 19) {
        $alerts[] = ['battery', 'yellow', "Device battery low: {$batteryLevel}%"];
    }
    return $alerts;
}

function allowedPatientSql(array $user, string $alias = 'p'): array
{
    [$where, $params] = getAccessiblePatientWhereClause($user, $alias);
    return [" AND {$where}", $params];
}

function auditLog(PDO $pdo, ?int $userId, string $action, string $description): void
{
    $stmt = $pdo->prepare('INSERT INTO audit_logs (user_id, action, description, ip_address) VALUES (?, ?, ?, ?)');
    $stmt->execute([$userId, $action, $description, $_SERVER['REMOTE_ADDR'] ?? '']);
}

function audit(PDO $pdo, ?int $userId, string $action, string $description): void
{
    auditLog($pdo, $userId, $action, $description);
}
