<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Request;
use App\Core\Response;
use App\Models\AuditLog;
use App\Models\User;

final class UserController extends Controller
{
    public function index(): void
    {
        Auth::requireRole(['admin']);
        Response::json(['success' => true, 'users' => (new User($this->pdo))->all()]);
    }

    public function save(): void
    {
        $admin = Auth::requireRole(['admin']);
        $data = Request::json();
        $users = new User($this->pdo);
        $audit = new AuditLog($this->pdo);
        if (!empty($data['create'])) {
            $role = (string)($data['role'] ?? '');
            if (empty($data['email']) || empty($data['full_name']) || empty($data['password']) || !in_array($role, ['admin', 'doctor', 'nurse', 'patient'], true)) {
                Response::json(['success' => false, 'message' => 'Invalid user data'], 400);
            }
            $users->create($data);
            $audit->create((int)$admin['id'], 'create user', "Created user {$data['email']}");
            Response::json(['success' => true, 'message' => 'User created']);
        }

        $targetId = (int)($data['id'] ?? 0);
        if ($targetId <= 0) {
            Response::json(['success' => false, 'message' => 'id is required'], 400);
        }
        $fields = [];
        foreach (['full_name', 'email', 'phone', 'status'] as $field) {
            if (array_key_exists($field, $data)) {
                $fields[$field] = trim((string)$data[$field]);
            }
        }
        if (array_key_exists('role', $data)) {
            if (!in_array($data['role'], ['admin', 'doctor', 'nurse', 'patient'], true)) {
                Response::json(['success' => false, 'message' => 'Invalid role'], 400);
            }
            $fields['role'] = $data['role'];
            $audit->create((int)$admin['id'], 'change user role', "Changed role for user {$targetId} to {$data['role']}");
        }
        if (!empty($data['password'])) {
            $fields['password_hash'] = password_hash((string)$data['password'], PASSWORD_DEFAULT);
            $audit->create((int)$admin['id'], 'reset password', "Reset password for user {$targetId}");
        }
        if (isset($data['status']) && $data['status'] === 'inactive') {
            $audit->create((int)$admin['id'], 'deactivate user', "Deactivated user {$targetId}");
        }
        if (!$fields) {
            Response::json(['success' => false, 'message' => 'No fields to update'], 400);
        }
        $users->update($targetId, $fields);
        $audit->create((int)$admin['id'], 'update user', "Updated user {$targetId}");
        Response::json(['success' => true, 'message' => 'User updated']);
    }

    public function profile(): void
    {
        $user = Auth::requireLogin();
        if ($_SERVER['REQUEST_METHOD'] === 'GET') {
            Response::json(['success' => true, 'user' => $user]);
        }
        $data = Request::json();
        $fields = [];
        if (array_key_exists('phone', $data)) {
            $fields['phone'] = trim((string)$data['phone']);
        }
        if (!empty($data['password'])) {
            $fields['password_hash'] = password_hash((string)$data['password'], PASSWORD_DEFAULT);
        }
        if (!$fields) {
            Response::json(['success' => false, 'message' => 'No allowed fields to update'], 400);
        }
        $model = new User($this->pdo);
        $model->update((int)$user['id'], $fields);
        $_SESSION['user'] = $model->publicById((int)$user['id']);
        (new AuditLog($this->pdo))->create((int)$user['id'], 'update user', 'Updated own profile');
        Response::json(['success' => true, 'message' => 'Profile updated', 'user' => $_SESSION['user']]);
    }
}
