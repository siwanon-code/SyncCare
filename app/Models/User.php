<?php
declare(strict_types=1);

namespace App\Models;

final class User extends BaseModel
{
    public function findByEmail(string $email): ?array
    {
        $stmt = $this->pdo->prepare('SELECT id, full_name, email, password_hash, role, phone, status FROM users WHERE email = ? LIMIT 1');
        $stmt->execute([$email]);
        $row = $stmt->fetch();
        return $row ?: null;
    }

    public function all(): array
    {
        return $this->pdo->query('SELECT id, full_name, email, role, phone, status, created_at FROM users ORDER BY role, full_name')->fetchAll();
    }

    public function create(array $data): void
    {
        $stmt = $this->pdo->prepare('INSERT INTO users (full_name, email, password_hash, role, phone, status) VALUES (?, ?, ?, ?, ?, ?)');
        $stmt->execute([
            $data['full_name'],
            $data['email'],
            password_hash($data['password'], PASSWORD_DEFAULT),
            $data['role'],
            $data['phone'] ?? null,
            $data['status'] ?? 'active',
        ]);
    }

    public function update(int $id, array $fields): void
    {
        if (!$fields) {
            return;
        }
        $sets = [];
        $params = [];
        foreach ($fields as $field => $value) {
            $sets[] = "{$field} = ?";
            $params[] = $value;
        }
        $params[] = $id;
        $stmt = $this->pdo->prepare('UPDATE users SET ' . implode(', ', $sets) . ', updated_at = CURRENT_TIMESTAMP WHERE id = ?');
        $stmt->execute($params);
    }

    public function publicById(int $id): ?array
    {
        $stmt = $this->pdo->prepare('SELECT id, full_name, email, role, phone, status FROM users WHERE id = ? LIMIT 1');
        $stmt->execute([$id]);
        $row = $stmt->fetch();
        return $row ?: null;
    }
}
