<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Core\Request;
use App\Core\Response;
use App\Core\Auth;
use App\Models\AuditLog;
use App\Models\User;

final class AuthController extends Controller
{
    public function login(): void
    {
        $data = Request::json();
        $email = trim((string)($data['email'] ?? ''));
        $password = (string)($data['password'] ?? '');
        if ($email === '' || $password === '') {
            Response::json(['success' => false, 'message' => 'Email and password are required'], 400);
        }

        $userModel = new User($this->pdo);
        $user = $userModel->findByEmail($email);
        if (!$user || $user['status'] !== 'active' || !password_verify($password, $user['password_hash'])) {
            Response::json(['success' => false, 'message' => 'Invalid email or password'], 401);
        }

        $this->pdo->prepare('UPDATE users SET last_login_at = NOW(), updated_at = CURRENT_TIMESTAMP WHERE id = ?')
            ->execute([(int)$user['id']]);
        unset($user['password_hash']);
        session_regenerate_id(true);
        $_SESSION['user'] = $user;
        (new AuditLog($this->pdo))->create((int)$user['id'], 'login', 'User logged in');
        Response::json(['success' => true, 'user' => $user]);
    }

    public function logout(): void
    {
        $user = Auth::requireLogin();
        (new AuditLog($this->pdo))->create((int)$user['id'], 'logout', 'User logged out');
        session_destroy();
        Response::json(['success' => true, 'message' => 'Logged out']);
    }
}
