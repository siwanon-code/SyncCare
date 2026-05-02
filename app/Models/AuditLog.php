<?php
declare(strict_types=1);

namespace App\Models;

final class AuditLog extends BaseModel
{
    public function create(?int $userId, string $action, string $description): void
    {
        $stmt = $this->pdo->prepare('INSERT INTO audit_logs (user_id, action, description, ip_address) VALUES (?, ?, ?, ?)');
        $stmt->execute([$userId, $action, $description, $_SERVER['REMOTE_ADDR'] ?? '']);
    }

    public function latest(int $limit = 200): array
    {
        $stmt = $this->pdo->prepare('SELECT al.*, u.full_name, u.role FROM audit_logs al LEFT JOIN users u ON u.id = al.user_id ORDER BY al.created_at DESC LIMIT ?');
        $stmt->bindValue(1, $limit, \PDO::PARAM_INT);
        $stmt->execute();
        return $stmt->fetchAll();
    }

    public function filtered(?string $fromDate = null, ?string $toDate = null, int $limit = 1000): array
    {
        $where = [];
        $params = [];

        if ($fromDate !== null) {
            $where[] = 'al.created_at >= ?';
            $params[] = $fromDate . ' 00:00:00';
        }

        if ($toDate !== null) {
            $where[] = 'al.created_at <= ?';
            $params[] = $toDate . ' 23:59:59';
        }

        $sql = 'SELECT al.*, u.full_name, u.role
                FROM audit_logs al
                LEFT JOIN users u ON u.id = al.user_id';

        if ($where !== []) {
            $sql .= ' WHERE ' . implode(' AND ', $where);
        }

        $sql .= ' ORDER BY al.created_at DESC LIMIT ?';
        $stmt = $this->pdo->prepare($sql);
        foreach ($params as $index => $value) {
            $stmt->bindValue($index + 1, $value);
        }
        $stmt->bindValue(count($params) + 1, $limit, \PDO::PARAM_INT);
        $stmt->execute();
        return $stmt->fetchAll();
    }
}
