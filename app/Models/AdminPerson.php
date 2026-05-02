<?php
declare(strict_types=1);

namespace App\Models;

use App\Core\Response;
use PDO;
use Throwable;

final class AdminPerson extends BaseModel
{
    private array $profileFields = ['title','first_name','last_name','gender','birth_date','phone','address','district','province','postal_code','profile_image','emergency_contact_name','emergency_contact_relation','emergency_contact_phone'];
    private array $patientFields = ['patient_code','hospital_number','blood_type','weight_kg','height_cm','chronic_diseases','drug_allergies','current_medications','caregiver_name','caregiver_relation','caregiver_phone','doctor_id','nurse_id','risk_level','status'];
    private array $staffFields = ['staff_code','license_number','specialty','department','ward','position','hospital_name','internal_phone','work_shift','telemedicine_room_url','status'];

    public function listUsers(array $filters = []): array
    {
        $where = ['1=1'];
        $params = [];
        foreach (['role' => 'u.role', 'status' => 'u.status'] as $key => $column) {
            if (!empty($filters[$key])) {
                $where[] = "{$column} = ?";
                $params[] = $filters[$key];
            }
        }
        if (!empty($filters['q'])) {
            $where[] = "(u.email LIKE ? OR up.first_name LIKE ? OR up.last_name LIKE ? OR u.full_name LIKE ?)";
            $q = '%' . $filters['q'] . '%';
            array_push($params, $q, $q, $q, $q);
        }
        $stmt = $this->pdo->prepare("SELECT u.id, u.email, u.role, u.status, u.last_login_at, u.created_at,
            COALESCE(CONCAT(up.first_name,' ',up.last_name), u.full_name) AS full_name, up.phone,
            sp.department, sp.staff_code, p.patient_code, p.risk_level
            FROM users u
            LEFT JOIN user_profiles up ON up.user_id = u.id
            LEFT JOIN staff_profiles sp ON sp.user_id = u.id
            LEFT JOIN patients p ON p.user_id = u.id
            WHERE " . implode(' AND ', $where) . " ORDER BY u.created_at DESC");
        $stmt->execute($params);
        return $stmt->fetchAll();
    }

    public function updateGenericUser(int $userId, array $data, int $adminId): void
    {
        if ($userId <= 0) {
            Response::json(['success' => false, 'message' => 'Invalid user id'], 400);
        }

        $allowedRoles = ['admin', 'doctor', 'nurse', 'patient'];
        $allowedStatus = ['active', 'inactive'];
        $email = trim((string)($data['email'] ?? ''));
        $fullName = trim((string)($data['full_name'] ?? ''));
        $phone = trim((string)($data['phone'] ?? ''));
        $role = trim((string)($data['role'] ?? ''));
        $status = trim((string)($data['status'] ?? ''));

        if ($email === '' || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
            Response::json(['success' => false, 'message' => 'Valid email is required'], 400);
        }
        if ($fullName === '') {
            Response::json(['success' => false, 'message' => 'Full name is required'], 400);
        }
        if (!in_array($role, $allowedRoles, true)) {
            Response::json(['success' => false, 'message' => 'Invalid role'], 400);
        }
        if (!in_array($status, $allowedStatus, true)) {
            Response::json(['success' => false, 'message' => 'Invalid status'], 400);
        }

        $dup = $this->pdo->prepare('SELECT id FROM users WHERE email = ? AND id <> ? LIMIT 1');
        $dup->execute([$email, $userId]);
        if ($dup->fetch()) {
            Response::json(['success' => false, 'message' => 'Email already exists'], 409);
        }

        $this->pdo->beginTransaction();
        try {
            $current = $this->pdo->prepare('SELECT role FROM users WHERE id = ? LIMIT 1');
            $current->execute([$userId]);
            $row = $current->fetch();
            if (!$row) {
                throw new \RuntimeException('User not found');
            }
            if ($row['role'] !== $role) {
                if (in_array($row['role'], ['doctor', 'nurse'], true) || in_array($role, ['doctor', 'nurse'], true)) {
                    Response::json(['success' => false, 'message' => 'Use the doctor/nurse form to change clinical staff roles'], 400);
                }
                if ($row['role'] === 'patient' || $role === 'patient') {
                    Response::json(['success' => false, 'message' => 'Use the patient form to change patient accounts'], 400);
                }
            }

            $this->pdo->prepare('UPDATE users SET full_name = ?, email = ?, phone = ?, role = ?, status = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?')
                ->execute([$fullName, $email, $phone !== '' ? $phone : null, $role, $status, $userId]);

            $parts = preg_split('/\s+/', $fullName, 2) ?: [$fullName];
            $firstName = $parts[0] ?? $fullName;
            $lastName = $parts[1] ?? '';
            $profileExists = $this->pdo->prepare('SELECT user_id FROM user_profiles WHERE user_id = ? LIMIT 1');
            $profileExists->execute([$userId]);
            if ($profileExists->fetch()) {
                $this->pdo->prepare('UPDATE user_profiles SET first_name = ?, last_name = ?, phone = ?, updated_at = CURRENT_TIMESTAMP WHERE user_id = ?')
                    ->execute([$firstName, $lastName, $phone !== '' ? $phone : null, $userId]);
            }

            if ($status === 'inactive') {
                $this->pdo->prepare("UPDATE patients SET status='inactive' WHERE user_id = ?")->execute([$userId]);
                $this->pdo->prepare("UPDATE staff_profiles SET status='inactive' WHERE user_id = ?")->execute([$userId]);
            }

            $this->audit($adminId, $row['role'] !== $role ? 'change user role' : 'update user', "Admin updated user {$userId}");
            $this->pdo->commit();
        } catch (Throwable $e) {
            $this->pdo->rollBack();
            Response::json(['success' => false, 'message' => 'Unable to update user'], 500);
        }
    }

    public function listPatients(array $filters = []): array
    {
        $where = ['1=1'];
        $params = [];
        foreach (['status' => 'p.status', 'risk_level' => 'p.risk_level'] as $key => $column) {
            if (!empty($filters[$key])) {
                $where[] = "{$column} = ?";
                $params[] = $filters[$key];
            }
        }
        if (!empty($filters['department'])) {
            $where[] = "(docsp.department = ? OR nsp.department = ?)";
            array_push($params, $filters['department'], $filters['department']);
        }
        if (!empty($filters['q'])) {
            $where[] = "(p.patient_code LIKE ? OR up.first_name LIKE ? OR up.last_name LIKE ? OR u.email LIKE ?)";
            $q = '%' . $filters['q'] . '%';
            array_push($params, $q, $q, $q, $q);
        }
        $stmt = $this->pdo->prepare("SELECT p.*, u.email, u.status AS account_status,
            COALESCE(CONCAT(up.first_name,' ',up.last_name), u.full_name, p.full_name) AS full_name,
            up.first_name, up.last_name, up.gender, up.birth_date, up.phone, up.address,
            COALESCE(CONCAT(docp.first_name,' ',docp.last_name), doc.full_name) AS doctor_name,
            COALESCE(CONCAT(nurp.first_name,' ',nurp.last_name), nur.full_name) AS nurse_name
            FROM patients p
            JOIN users u ON u.id = p.user_id
            LEFT JOIN user_profiles up ON up.user_id = u.id
            LEFT JOIN users doc ON doc.id = p.doctor_id
            LEFT JOIN user_profiles docp ON docp.user_id = doc.id
            LEFT JOIN staff_profiles docsp ON docsp.user_id = doc.id
            LEFT JOIN users nur ON nur.id = p.nurse_id
            LEFT JOIN user_profiles nurp ON nurp.user_id = nur.id
            LEFT JOIN staff_profiles nsp ON nsp.user_id = nur.id
            WHERE " . implode(' AND ', $where) . " ORDER BY p.created_at DESC");
        $stmt->execute($params);
        return $stmt->fetchAll();
    }

    public function patientForEdit(int $patientId): ?array
    {
        $stmt = $this->pdo->prepare("SELECT p.*, u.email, u.phone AS user_phone, u.status AS account_status,
            up.title, up.first_name, up.last_name, up.gender AS profile_gender, up.birth_date AS profile_birth_date,
            up.phone, up.address, up.district, up.province, up.postal_code, up.profile_image,
            up.emergency_contact_name, up.emergency_contact_relation, up.emergency_contact_phone
            FROM patients p
            JOIN users u ON u.id = p.user_id
            LEFT JOIN user_profiles up ON up.user_id = u.id
            WHERE p.id = ?
            LIMIT 1");
        $stmt->execute([$patientId]);
        $row = $stmt->fetch();
        if (!$row) {
            return null;
        }
        $row['status'] = $row['account_status'];
        $row['phone'] = $row['phone'] ?? $row['user_phone'];
        $row['gender'] = $row['profile_gender'] ?? $row['gender'];
        $row['birth_date'] = $row['profile_birth_date'] ?? $row['birth_date'];
        return $row;
    }

    public function listStaff(string $type, array $filters = []): array
    {
        $where = ['u.role = ?', 'sp.staff_type = ?'];
        $params = [$type, $type];
        foreach (['status' => 'sp.status', 'department' => 'sp.department'] as $key => $column) {
            if (!empty($filters[$key])) {
                $where[] = "{$column} = ?";
                $params[] = $filters[$key];
            }
        }
        if (!empty($filters['ward']) && $type === 'nurse') {
            $where[] = 'sp.ward = ?';
            $params[] = $filters['ward'];
        }
        if (!empty($filters['q'])) {
            $where[] = "(sp.staff_code LIKE ? OR up.first_name LIKE ? OR up.last_name LIKE ? OR u.email LIKE ? OR sp.specialty LIKE ?)";
            $q = '%' . $filters['q'] . '%';
            array_push($params, $q, $q, $q, $q, $q);
        }
        $stmt = $this->pdo->prepare("SELECT u.id AS user_id, u.email, u.role, u.status AS account_status,
            COALESCE(CONCAT(up.first_name,' ',up.last_name), u.full_name) AS full_name,
            up.*, sp.*
            FROM users u
            JOIN staff_profiles sp ON sp.user_id = u.id
            LEFT JOIN user_profiles up ON up.user_id = u.id
            WHERE " . implode(' AND ', $where) . " ORDER BY sp.created_at DESC");
        $stmt->execute($params);
        return $stmt->fetchAll();
    }

    public function staffForEdit(string $type, int $userId): ?array
    {
        $stmt = $this->pdo->prepare("SELECT u.id AS user_id, u.email, u.status AS account_status,
            up.title, up.first_name, up.last_name, up.gender, up.birth_date, up.phone, up.address,
            up.district, up.province, up.postal_code, up.profile_image,
            up.emergency_contact_name, up.emergency_contact_relation, up.emergency_contact_phone,
            sp.*
            FROM users u
            JOIN staff_profiles sp ON sp.user_id = u.id AND sp.staff_type = ?
            LEFT JOIN user_profiles up ON up.user_id = u.id
            WHERE u.id = ? AND u.role = ?
            LIMIT 1");
        $stmt->execute([$type, $userId, $type]);
        $row = $stmt->fetch();
        if (!$row) {
            return null;
        }
        $row['status'] = $row['account_status'];
        return $row;
    }

    public function createPatient(array $data, int $adminId): int
    {
        $this->validateCommon($data, true);
        $this->validatePatient($data);
        $this->pdo->beginTransaction();
        try {
            $userId = $this->insertUser($data, 'patient');
            $this->upsertProfile($userId, $data);
            $this->insertPatient($userId, $data);
            $this->audit($adminId, 'create_patient', 'Admin created patient ' . $data['patient_code']);
            $this->pdo->commit();
            return $userId;
        } catch (Throwable $e) {
            $this->pdo->rollBack();
            Response::json(['success' => false, 'message' => 'Unable to create patient'], 500);
        }
    }

    public function createStaff(array $data, string $type, int $adminId): int
    {
        $this->validateCommon($data, true);
        $this->validateStaff($data, $type);
        $this->pdo->beginTransaction();
        try {
            $userId = $this->insertUser($data, $type);
            $this->upsertProfile($userId, $data);
            $this->insertStaff($userId, $data, $type);
            $this->audit($adminId, 'create_' . $type, 'Admin created ' . $type . ' ' . $data['staff_code']);
            $this->pdo->commit();
            return $userId;
        } catch (Throwable $e) {
            $this->pdo->rollBack();
            Response::json(['success' => false, 'message' => 'Unable to create ' . $type], 500);
        }
    }

    public function updatePatient(int $patientId, array $data, int $adminId): void
    {
        $row = $this->patientById($patientId);
        if (!$row) Response::json(['success' => false, 'message' => 'Patient not found'], 404);
        $this->validateCommon($data, false, (int)$row['user_id']);
        $this->validatePatient($data, $patientId);
        $this->pdo->beginTransaction();
        try {
            $this->updateUser((int)$row['user_id'], $data, 'patient');
            $this->upsertProfile((int)$row['user_id'], $data);
            $this->updateTable('patients', 'id', $patientId, $data, $this->patientFields);
            $this->pdo->prepare('UPDATE patients SET full_name = ?, gender = ?, birth_date = ?, age = ?, address = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?')
                ->execute([
                    trim(($data['first_name'] ?? '') . ' ' . ($data['last_name'] ?? '')),
                    $data['gender'] ?? 'other',
                    $data['birth_date'] ?? null,
                    $this->age($data['birth_date'] ?? null),
                    $data['address'] ?? null,
                    $patientId,
                ]);
            $this->audit($adminId, 'update_patient', 'Admin updated patient ' . $patientId);
            $this->pdo->commit();
        } catch (Throwable $e) {
            $this->pdo->rollBack();
            Response::json(['success' => false, 'message' => 'Unable to update patient'], 500);
        }
    }

    public function updateStaff(int $userId, array $data, string $type, int $adminId): void
    {
        $this->validateCommon($data, false, $userId);
        $this->validateStaff($data, $type, $userId);
        $this->pdo->beginTransaction();
        try {
            $this->updateUser($userId, $data, $type);
            $this->upsertProfile($userId, $data);
            $this->updateTable('staff_profiles', 'user_id', $userId, $data, $this->staffFields);
            $this->audit($adminId, 'update_' . $type, 'Admin updated ' . $type . ' ' . $userId);
            $this->pdo->commit();
        } catch (Throwable $e) {
            $this->pdo->rollBack();
            Response::json(['success' => false, 'message' => 'Unable to update ' . $type], 500);
        }
    }

    public function assignCareTeam(int $patientId, ?int $doctorId, ?int $nurseId, int $adminId): void
    {
        if (!$this->patientById($patientId)) Response::json(['success' => false, 'message' => 'Patient not found'], 404);
        if ($doctorId && !$this->userHasRole($doctorId, 'doctor')) Response::json(['success' => false, 'message' => 'doctor_id must be a doctor'], 400);
        if ($nurseId && !$this->userHasRole($nurseId, 'nurse')) Response::json(['success' => false, 'message' => 'nurse_id must be a nurse'], 400);
        $stmt = $this->pdo->prepare('UPDATE patients SET doctor_id = ?, nurse_id = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?');
        $stmt->execute([$doctorId ?: null, $nurseId ?: null, $patientId]);
        $this->audit($adminId, 'assign doctor/nurse to patient', "Assigned care team to patient {$patientId}");
    }

    public function resetPassword(int $userId, string $password, int $adminId): void
    {
        if (strlen($password) < 6) Response::json(['success' => false, 'message' => 'Password must be at least 6 characters'], 400);
        $stmt = $this->pdo->prepare('UPDATE users SET password_hash = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?');
        $stmt->execute([password_hash($password, PASSWORD_DEFAULT), $userId]);
        $this->audit($adminId, 'reset_password', "Admin reset password for user {$userId}");
    }

    public function deactivateUser(int $userId, int $adminId): void
    {
        if ($userId === $adminId) Response::json(['success' => false, 'message' => 'You cannot deactivate your own account'], 400);
        $stmt = $this->pdo->prepare("UPDATE users SET status='inactive' WHERE id = ?");
        $stmt->execute([$userId]);
        $this->pdo->prepare("UPDATE patients SET status='inactive' WHERE user_id = ?")->execute([$userId]);
        $this->pdo->prepare("UPDATE staff_profiles SET status='inactive' WHERE user_id = ?")->execute([$userId]);
        $this->audit($adminId, 'deactivate_user', "Admin deactivated user {$userId}");
    }

    private function insertUser(array $data, string $role): int
    {
        $fullName = trim(($data['first_name'] ?? '') . ' ' . ($data['last_name'] ?? ''));
        $stmt = $this->pdo->prepare('INSERT INTO users (full_name, email, password_hash, role, phone, status) VALUES (?, ?, ?, ?, ?, ?)');
        $stmt->execute([$fullName, $data['email'], password_hash($data['password'], PASSWORD_DEFAULT), $role, $data['phone'] ?? null, $data['status'] ?? 'active']);
        return (int)$this->pdo->lastInsertId();
    }

    private function updateUser(int $userId, array $data, string $role): void
    {
        $fields = [];
        $params = [];
        if (isset($data['email'])) { $fields[] = 'email=?'; $params[] = $data['email']; }
        if (isset($data['status'])) { $fields[] = 'status=?'; $params[] = $data['status']; }
        if (!empty($data['password'])) { $fields[] = 'password_hash=?'; $params[] = password_hash($data['password'], PASSWORD_DEFAULT); }
        if (isset($data['first_name'], $data['last_name'])) { $fields[] = 'full_name=?'; $params[] = trim($data['first_name'] . ' ' . $data['last_name']); }
        if (isset($data['phone'])) { $fields[] = 'phone=?'; $params[] = $data['phone']; }
        if (!$fields) return;
        $fields[] = 'role=?'; $params[] = $role;
        $params[] = $userId;
        $this->pdo->prepare('UPDATE users SET ' . implode(',', $fields) . ', updated_at=CURRENT_TIMESTAMP WHERE id=?')->execute($params);
    }

    private function upsertProfile(int $userId, array $data): void
    {
        $payload = array_intersect_key($data, array_flip($this->profileFields));
        $payload['user_id'] = $userId;
        $columns = array_keys($payload);
        $updates = array_map(static fn($c) => "{$c}=VALUES({$c})", array_diff($columns, ['user_id']));
        $sql = 'INSERT INTO user_profiles (' . implode(',', $columns) . ') VALUES (' . implode(',', array_fill(0, count($columns), '?')) . ') ON DUPLICATE KEY UPDATE ' . implode(',', $updates);
        $this->pdo->prepare($sql)->execute(array_values($payload));
    }

    private function insertPatient(int $userId, array $data): void
    {
        $payload = array_intersect_key($data, array_flip($this->patientFields));
        $payload['user_id'] = $userId;
        $payload['full_name'] = trim(($data['first_name'] ?? '') . ' ' . ($data['last_name'] ?? ''));
        $payload['gender'] = $data['gender'] ?? 'other';
        $payload['birth_date'] = $data['birth_date'] ?? null;
        $payload['age'] = $this->age($payload['birth_date']);
        $payload['address'] = $data['address'] ?? null;
        $columns = array_keys($payload);
        $this->pdo->prepare('INSERT INTO patients (' . implode(',', $columns) . ') VALUES (' . implode(',', array_fill(0, count($columns), '?')) . ')')->execute(array_values($payload));
    }

    private function insertStaff(int $userId, array $data, string $type): void
    {
        $payload = array_intersect_key($data, array_flip($this->staffFields));
        $payload['user_id'] = $userId;
        $payload['staff_type'] = $type;
        $columns = array_keys($payload);
        $this->pdo->prepare('INSERT INTO staff_profiles (' . implode(',', $columns) . ') VALUES (' . implode(',', array_fill(0, count($columns), '?')) . ')')->execute(array_values($payload));
    }

    private function updateTable(string $table, string $key, int $id, array $data, array $allowed): void
    {
        $fields = [];
        $params = [];
        foreach ($allowed as $field) {
            if (array_key_exists($field, $data)) {
                $fields[] = "{$field}=?";
                $params[] = $data[$field] === '' ? null : $data[$field];
            }
        }
        if (!$fields) return;
        $params[] = $id;
        $this->pdo->prepare("UPDATE {$table} SET " . implode(',', $fields) . ", updated_at=CURRENT_TIMESTAMP WHERE {$key}=?")->execute($params);
    }

    private function validateCommon(array $data, bool $create, ?int $ignoreUserId = null): void
    {
        if (empty($data['first_name']) || empty($data['last_name'])) Response::json(['success' => false, 'message' => 'First name and last name are required'], 400);
        if (!empty($data['status']) && !in_array($data['status'], ['active','inactive'], true)) Response::json(['success' => false, 'message' => 'Invalid status'], 400);
        if (!empty($data['phone']) && !preg_match('/^[0-9+\\-\\s]{6,30}$/', $data['phone'])) Response::json(['success' => false, 'message' => 'Invalid phone format'], 400);
        if ($create && (empty($data['password']) || strlen((string)$data['password']) < 6)) Response::json(['success' => false, 'message' => 'Password must be at least 6 characters'], 400);
        if (!empty($data['password']) && strlen((string)$data['password']) < 6) Response::json(['success' => false, 'message' => 'Password must be at least 6 characters'], 400);
        if (!empty($data['confirm_password']) && ($data['password'] ?? '') !== $data['confirm_password']) Response::json(['success' => false, 'message' => 'Passwords do not match'], 400);
        if (empty($data['email']) || !filter_var($data['email'], FILTER_VALIDATE_EMAIL)) Response::json(['success' => false, 'message' => 'Valid email is required'], 400);
        $stmt = $this->pdo->prepare('SELECT id FROM users WHERE email=? AND (? IS NULL OR id<>?) LIMIT 1');
        $stmt->execute([$data['email'], $ignoreUserId, $ignoreUserId]);
        if ($stmt->fetch()) Response::json(['success' => false, 'message' => 'Email already exists'], 400);
    }

    private function validatePatient(array $data, ?int $ignorePatientId = null): void
    {
        if (empty($data['patient_code'])) Response::json(['success' => false, 'message' => 'patient_code is required'], 400);
        if (!empty($data['risk_level']) && !in_array($data['risk_level'], ['green','yellow','red'], true)) Response::json(['success' => false, 'message' => 'Invalid risk level'], 400);
        foreach (['weight_kg','height_cm'] as $field) {
            if (isset($data[$field]) && $data[$field] !== '' && (float)$data[$field] <= 0) Response::json(['success' => false, 'message' => "{$field} must be positive"], 400);
        }
        if (!empty($data['doctor_id']) && !$this->userHasRole((int)$data['doctor_id'], 'doctor')) Response::json(['success' => false, 'message' => 'doctor_id must be a doctor'], 400);
        if (!empty($data['nurse_id']) && !$this->userHasRole((int)$data['nurse_id'], 'nurse')) Response::json(['success' => false, 'message' => 'nurse_id must be a nurse'], 400);
        $stmt = $this->pdo->prepare('SELECT id FROM patients WHERE patient_code=? AND (? IS NULL OR id<>?) LIMIT 1');
        $stmt->execute([$data['patient_code'], $ignorePatientId, $ignorePatientId]);
        if ($stmt->fetch()) Response::json(['success' => false, 'message' => 'Patient code already exists'], 400);
    }

    private function validateStaff(array $data, string $type, ?int $ignoreUserId = null): void
    {
        if (empty($data['staff_code'])) Response::json(['success' => false, 'message' => 'staff_code is required'], 400);
        $stmt = $this->pdo->prepare('SELECT user_id FROM staff_profiles WHERE staff_code=? AND (? IS NULL OR user_id<>?) LIMIT 1');
        $stmt->execute([$data['staff_code'], $ignoreUserId, $ignoreUserId]);
        if ($stmt->fetch()) Response::json(['success' => false, 'message' => 'Staff code already exists'], 400);
        if (!empty($data['license_number'])) {
            $stmt = $this->pdo->prepare('SELECT user_id FROM staff_profiles WHERE license_number=? AND (? IS NULL OR user_id<>?) LIMIT 1');
            $stmt->execute([$data['license_number'], $ignoreUserId, $ignoreUserId]);
            if ($stmt->fetch()) Response::json(['success' => false, 'message' => 'License number already exists'], 400);
        }
    }

    private function userHasRole(int $userId, string $role): bool
    {
        $stmt = $this->pdo->prepare('SELECT id FROM users WHERE id=? AND role=? LIMIT 1');
        $stmt->execute([$userId, $role]);
        return (bool)$stmt->fetch();
    }

    private function patientById(int $patientId): ?array
    {
        $stmt = $this->pdo->prepare('SELECT * FROM patients WHERE id=? LIMIT 1');
        $stmt->execute([$patientId]);
        $row = $stmt->fetch();
        return $row ?: null;
    }

    private function audit(int $adminId, string $action, string $description): void
    {
        $this->pdo->prepare('INSERT INTO audit_logs (user_id, action, description, ip_address) VALUES (?, ?, ?, ?)')->execute([$adminId, $action, $description, $_SERVER['REMOTE_ADDR'] ?? '']);
    }

    private function age(?string $birthDate): ?int
    {
        if (!$birthDate) return null;
        return (int)date_diff(date_create($birthDate), date_create('today'))->y;
    }
}
