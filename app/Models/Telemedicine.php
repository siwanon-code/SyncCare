<?php
declare(strict_types=1);

namespace App\Models;

final class Telemedicine extends BaseModel
{
    public function sessionsFor(array $user): array
    {
        [$where, $params] = $this->sessionScope($user);
        $stmt = $this->pdo->prepare("SELECT ts.*, p.full_name AS patient_name, p.patient_code,
            doc.full_name AS doctor_name, nurse.full_name AS nurse_name
            FROM telemedicine_sessions ts
            JOIN patients p ON p.id = ts.patient_id
            LEFT JOIN users doc ON doc.id = ts.doctor_id
            LEFT JOIN users nurse ON nurse.id = p.nurse_id
            WHERE {$where}
            ORDER BY FIELD(ts.session_status, 'active','scheduled','completed','cancelled'), ts.scheduled_at DESC
            LIMIT 100");
        $stmt->execute($params);
        return $stmt->fetchAll();
    }

    public function findSession(int $sessionId): ?array
    {
        $stmt = $this->pdo->prepare("SELECT ts.*, p.full_name AS patient_name, p.patient_code, p.user_id AS patient_user_id,
            p.nurse_id, p.doctor_id AS assigned_doctor_id, doc.full_name AS doctor_name
            FROM telemedicine_sessions ts
            JOIN patients p ON p.id = ts.patient_id
            LEFT JOIN users doc ON doc.id = ts.doctor_id
            WHERE ts.id = ?
            LIMIT 1");
        $stmt->execute([$sessionId]);
        $row = $stmt->fetch();
        return $row ?: null;
    }

    public function canAccessSession(array $user, int $sessionId): bool
    {
        $session = $this->findSession($sessionId);
        if (!$session) {
            return false;
        }
        return $this->canAccessSessionRow($user, $session);
    }

    public function canAccessSessionRow(array $user, array $session): bool
    {
        return match ($user['role']) {
            'admin' => true,
            'patient' => (int)$session['patient_user_id'] === (int)$user['id'],
            'nurse' => (int)$session['nurse_id'] === (int)$user['id'],
            'doctor' => (int)$session['doctor_id'] === (int)$user['id'] || (int)$session['assigned_doctor_id'] === (int)$user['id'],
            default => false,
        };
    }

    public function createSession(array $user, array $data): int
    {
        $patientId = (int)($data['patient_id'] ?? 0);
        $doctorId = (int)($data['doctor_id'] ?? ($user['role'] === 'doctor' ? $user['id'] : 0));
        if ($patientId <= 0 || $doctorId <= 0) {
            throw new \InvalidArgumentException('patient_id and doctor_id are required');
        }
        if (!in_array($user['role'], ['admin', 'doctor'], true)) {
            throw new \RuntimeException('Permission denied', 403);
        }

        $patient = $this->patientForSession($patientId);
        if (!$patient) {
            throw new \InvalidArgumentException('Patient not found');
        }
        if ($user['role'] === 'doctor' && (int)$patient['doctor_id'] !== (int)$user['id']) {
            throw new \RuntimeException('Permission denied', 403);
        }
        if (!$this->userHasRole($doctorId, 'doctor')) {
            throw new \InvalidArgumentException('doctor_id must be a doctor');
        }

        $title = trim((string)($data['session_title'] ?? 'Remote consultation'));
        $scheduledAt = trim((string)($data['scheduled_at'] ?? date('Y-m-d H:i:s')));
        $stmt = $this->pdo->prepare("INSERT INTO telemedicine_sessions
            (patient_id, doctor_id, session_title, session_status, session_url, scheduled_at)
            VALUES (?, ?, ?, 'scheduled', NULL, ?)");
        $stmt->execute([$patientId, $doctorId, $title, $scheduledAt]);
        $id = (int)$this->pdo->lastInsertId();
        $roomUrl = 'telemedicine-room.php?session_id=' . $id;
        $this->pdo->prepare('UPDATE telemedicine_sessions SET session_url = ? WHERE id = ?')->execute([$roomUrl, $id]);
        return $id;
    }

    public function updateStatus(int $sessionId, string $status): void
    {
        if (!in_array($status, ['scheduled', 'active', 'completed', 'cancelled'], true)) {
            throw new \InvalidArgumentException('Invalid session status');
        }
        $stmt = $this->pdo->prepare('UPDATE telemedicine_sessions SET session_status = ? WHERE id = ?');
        $stmt->execute([$status, $sessionId]);
    }

    public function clearSignals(int $sessionId): void
    {
        $this->pdo->prepare('DELETE FROM telemedicine_signals WHERE session_id = ?')->execute([$sessionId]);
    }

    public function addSignal(int $sessionId, int $senderUserId, string $type, array $payload): int
    {
        if (!in_array($type, ['offer', 'answer', 'candidate', 'leave'], true)) {
            throw new \InvalidArgumentException('Invalid signal type');
        }
        $stmt = $this->pdo->prepare('INSERT INTO telemedicine_signals (session_id, sender_user_id, signal_type, payload) VALUES (?, ?, ?, ?)');
        $stmt->execute([$sessionId, $senderUserId, $type, json_encode($payload, JSON_UNESCAPED_UNICODE)]);
        return (int)$this->pdo->lastInsertId();
    }

    public function signalsAfter(int $sessionId, int $afterId, int $currentUserId): array
    {
        $stmt = $this->pdo->prepare("SELECT id, sender_user_id, signal_type, payload, created_at
            FROM telemedicine_signals
            WHERE session_id = ? AND id > ? AND sender_user_id <> ?
            ORDER BY id ASC
            LIMIT 100");
        $stmt->execute([$sessionId, $afterId, $currentUserId]);
        $rows = $stmt->fetchAll();
        foreach ($rows as &$row) {
            $decoded = json_decode((string)$row['payload'], true);
            $row['payload'] = is_array($decoded) ? $decoded : [];
        }
        return $rows;
    }

    public function incomingCalls(array $user): array
    {
        [$where, $params] = $this->sessionScope($user);
        $params[] = (int)$user['id'];
        $stmt = $this->pdo->prepare("SELECT s.id AS signal_id, s.sender_user_id, s.created_at AS called_at,
            caller.full_name AS caller_name, caller.role AS caller_role,
            ts.id AS session_id, ts.session_title, ts.session_url, ts.session_status,
            p.full_name AS patient_name, doc.full_name AS doctor_name
            FROM telemedicine_signals s
            JOIN telemedicine_sessions ts ON ts.id = s.session_id
            JOIN patients p ON p.id = ts.patient_id
            LEFT JOIN users doc ON doc.id = ts.doctor_id
            LEFT JOIN users caller ON caller.id = s.sender_user_id
            WHERE {$where}
              AND s.sender_user_id <> ?
              AND s.signal_type = 'offer'
              AND s.created_at >= DATE_SUB(NOW(), INTERVAL 2 MINUTE)
            ORDER BY s.id DESC
            LIMIT 3");
        $stmt->execute($params);
        return $stmt->fetchAll();
    }

    private function sessionScope(array $user): array
    {
        return match ($user['role']) {
            'admin' => ['1=1', []],
            'patient' => ['p.user_id = ?', [(int)$user['id']]],
            'nurse' => ['p.nurse_id = ?', [(int)$user['id']]],
            'doctor' => ['ts.doctor_id = ?', [(int)$user['id']]],
            default => ['1=0', []],
        };
    }

    private function patientForSession(int $patientId): ?array
    {
        $stmt = $this->pdo->prepare('SELECT id, doctor_id FROM patients WHERE id = ? LIMIT 1');
        $stmt->execute([$patientId]);
        $row = $stmt->fetch();
        return $row ?: null;
    }

    private function userHasRole(int $userId, string $role): bool
    {
        $stmt = $this->pdo->prepare('SELECT id FROM users WHERE id = ? AND role = ? AND status = "active" LIMIT 1');
        $stmt->execute([$userId, $role]);
        return (bool)$stmt->fetch();
    }
}
