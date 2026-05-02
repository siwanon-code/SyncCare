<?php
declare(strict_types=1);

namespace App\Models;

use PDO;

final class AiKnowledge extends BaseModel
{
    public function documents(): array
    {
        return $this->pdo->query("SELECT d.*, u.full_name AS uploaded_by_name,
            (SELECT COUNT(*) FROM ai_document_chunks c WHERE c.document_id = d.id) AS chunks
            FROM ai_documents d
            LEFT JOIN users u ON u.id = d.uploaded_by
            ORDER BY d.created_at DESC")->fetchAll();
    }

    public function createDocument(array $data, array $chunks): int
    {
        $this->pdo->beginTransaction();
        try {
            $stmt = $this->pdo->prepare('INSERT INTO ai_documents (title, original_filename, stored_filename, mime_type, file_size, status, uploaded_by) VALUES (?, ?, ?, ?, ?, ?, ?)');
            $stmt->execute([
                $data['title'],
                $data['original_filename'],
                $data['stored_filename'],
                $data['mime_type'],
                $data['file_size'],
                $chunks ? 'indexed' : 'failed',
                $data['uploaded_by'],
            ]);
            $documentId = (int)$this->pdo->lastInsertId();
            $chunkStmt = $this->pdo->prepare('INSERT INTO ai_document_chunks (document_id, chunk_index, content) VALUES (?, ?, ?)');
            foreach ($chunks as $index => $chunk) {
                $chunkStmt->execute([$documentId, $index, $chunk]);
            }
            $this->pdo->commit();
            return $documentId;
        } catch (\Throwable $e) {
            $this->pdo->rollBack();
            throw $e;
        }
    }

    public function search(string $query, int $limit = 5): array
    {
        $terms = $this->keywords($query);
        if ($terms === []) {
            return [];
        }

        $rows = $this->pdo->query("SELECT c.id, c.document_id, c.content, d.title
            FROM ai_document_chunks c
            JOIN ai_documents d ON d.id = c.document_id
            WHERE d.status = 'indexed'
            ORDER BY c.id DESC
            LIMIT 800")->fetchAll();

        $scored = [];
        foreach ($rows as $row) {
            $haystack = mb_strtolower((string)$row['content']);
            $score = 0;
            foreach ($terms as $term) {
                if (mb_strpos($haystack, $term) !== false) {
                    $score++;
                }
            }
            if ($score > 0) {
                $row['score'] = $score;
                $scored[] = $row;
            }
        }

        usort($scored, static fn($a, $b) => $b['score'] <=> $a['score']);
        return array_slice($scored, 0, $limit);
    }

    public function saveChat(int $userId, string $role, string $question, string $answer, string $sourceType): void
    {
        $stmt = $this->pdo->prepare('INSERT INTO ai_chat_messages (user_id, user_role, question, answer, source_type) VALUES (?, ?, ?, ?, ?)');
        $stmt->execute([$userId, $role, $question, $answer, $sourceType]);
    }

    public function history(int $userId, int $limit = 20): array
    {
        $stmt = $this->pdo->prepare('SELECT question, answer, source_type, created_at FROM ai_chat_messages WHERE user_id = ? ORDER BY created_at DESC LIMIT ?');
        $stmt->bindValue(1, $userId, PDO::PARAM_INT);
        $stmt->bindValue(2, $limit, PDO::PARAM_INT);
        $stmt->execute();
        return $stmt->fetchAll();
    }

    public function roleContext(array $user): array
    {
        $context = [];
        if ($user['role'] === 'admin') {
            $context[] = 'Admin scope: can view system summary, users, devices, alerts, reports and audit logs.';
            $context[] = 'System users: ' . (int)$this->pdo->query('SELECT COUNT(*) FROM users')->fetchColumn();
            $context[] = 'Patients: ' . (int)$this->pdo->query('SELECT COUNT(*) FROM patients')->fetchColumn();
            $context[] = 'Devices: ' . (int)$this->pdo->query('SELECT COUNT(*) FROM devices')->fetchColumn();
            $context[] = 'Open alerts: ' . (int)$this->pdo->query("SELECT COUNT(*) FROM alerts WHERE status='open'")->fetchColumn();
        } else {
            [$where, $params] = \App\Core\Auth::patientWhere($user, 'p');
            $stmt = $this->pdo->prepare("SELECT p.full_name, p.patient_code, p.risk_level, v.heart_rate, v.spo2, v.temperature, v.recorded_at
                FROM patients p
                LEFT JOIN vital_signs v ON v.id = (SELECT id FROM vital_signs WHERE patient_id = p.id AND is_valid = 1 ORDER BY recorded_at DESC LIMIT 1)
                WHERE {$where}
                ORDER BY p.full_name
                LIMIT 8");
            $stmt->execute($params);
            foreach ($stmt->fetchAll() as $patient) {
                $context[] = sprintf(
                    'Patient %s (%s), risk %s, latest HR %s bpm, SpO2 %s%%, Temp %s C at %s.',
                    $patient['full_name'],
                    $patient['patient_code'],
                    $patient['risk_level'],
                    $patient['heart_rate'] ?? '--',
                    $patient['spo2'] ?? '--',
                    $patient['temperature'] ?? '--',
                    $patient['recorded_at'] ?? '--'
                );
            }
        }
        return $context;
    }

    private function keywords(string $query): array
    {
        $words = preg_split('/[^\p{L}\p{N}_]+/u', mb_strtolower($query)) ?: [];
        $stop = ['the','and','for','with','from','this','that','what','how','why','คือ','อะไร','ทำไม','อย่างไร','ของ','ใน','ที่','และ','หรือ','ระบบ'];
        $out = [];
        foreach ($words as $word) {
            $word = trim($word);
            if (mb_strlen($word) < 2 || in_array($word, $stop, true)) {
                continue;
            }
            $out[$word] = true;
        }
        return array_keys($out);
    }
}
