<?php
declare(strict_types=1);

namespace App\Core;

use PDO;

final class Auth
{
    public static function currentUser(): ?array
    {
        return $_SESSION['user'] ?? null;
    }

    public static function requireLogin(): array
    {
        $user = self::currentUser();
        if (!$user) {
            Response::json(['success' => false, 'message' => 'Authentication required'], 401);
        }
        self::requireCsrfForUnsafeMethod();
        return $user;
    }

    public static function requireRole(array $roles): array
    {
        $user = self::requireLogin();
        if (!in_array($user['role'], $roles, true)) {
            Response::json(['success' => false, 'message' => 'Permission denied'], 403);
        }
        return $user;
    }

    public static function pageRequireLogin(?array $roles = null): array
    {
        $user = self::currentUser();
        if (!$user) {
            Response::redirect('login.php');
        }
        if ($roles !== null && !in_array($user['role'], $roles, true)) {
            http_response_code(403);
            echo 'Permission denied';
            exit;
        }
        return $user;
    }

    public static function canAccessPatient(PDO $pdo, array $user, int $patientId): bool
    {
        if ($patientId <= 0) {
            return false;
        }
        if ($user['role'] === 'admin') {
            return true;
        }
        $column = match ($user['role']) {
            'patient' => 'user_id',
            'nurse' => 'nurse_id',
            'doctor' => 'doctor_id',
            default => null,
        };
        if ($column === null) {
            return false;
        }
        $stmt = $pdo->prepare("SELECT id FROM patients WHERE id = ? AND {$column} = ? LIMIT 1");
        $stmt->execute([$patientId, (int)$user['id']]);
        return (bool)$stmt->fetch();
    }

    public static function requirePatientAccess(PDO $pdo, array $user, int $patientId): void
    {
        if (!self::canAccessPatient($pdo, $user, $patientId)) {
            Response::json(['success' => false, 'message' => 'Permission denied'], 403);
        }
    }

    public static function patientWhere(array $user, string $alias = 'p'): array
    {
        return match ($user['role']) {
            'admin' => ['1=1', []],
            'patient' => ["{$alias}.user_id = ?", [(int)$user['id']]],
            'nurse' => ["{$alias}.nurse_id = ?", [(int)$user['id']]],
            'doctor' => ["{$alias}.doctor_id = ?", [(int)$user['id']]],
            default => ['1=0', []],
        };
    }

    private static function requireCsrfForUnsafeMethod(): void
    {
        $method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
        if (in_array($method, ['GET', 'HEAD', 'OPTIONS'], true)) {
            return;
        }

        $headers = function_exists('getallheaders') ? getallheaders() : [];
        $provided = '';
        foreach ($headers as $name => $value) {
            if (strtolower((string)$name) === 'x-csrf-token') {
                $provided = (string)$value;
                break;
            }
        }

        $expected = (string)($_SESSION['csrf_token'] ?? '');
        if ($expected === '' || $provided === '' || !hash_equals($expected, $provided)) {
            Response::json(['success' => false, 'message' => 'Invalid CSRF token'], 419);
        }
    }
}
