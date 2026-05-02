<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Request;
use App\Core\Response;
use App\Models\AiKnowledge;
use App\Models\AuditLog;
use App\Models\Setting;

final class AiController extends Controller
{
    public function chat(): void
    {
        $user = Auth::requireLogin();
        $data = Request::json();
        $question = trim((string)($data['message'] ?? ''));
        if ($question === '') {
            Response::json(['success' => false, 'message' => 'Message is required'], 400);
        }

        $knowledge = new AiKnowledge($this->pdo);
        $settings = new Setting($this->pdo);
        $context = $knowledge->roleContext($user);
        $chunks = $knowledge->search($question, 5);
        $threshold = max(1, (int)$settings->get('AI_LOCAL_THRESHOLD', '1'));
        $score = array_sum(array_map(static fn($row) => (int)$row['score'], $chunks));

        $followUpAnswer = $this->followUpAnswer($question, $user, $knowledge);
        if ($followUpAnswer !== null) {
            $knowledge->saveChat((int)$user['id'], (string)$user['role'], $question, $followUpAnswer, 'system');
            Response::json(['success' => true, 'answer' => $followUpAnswer, 'source_type' => 'system', 'sources' => []]);
        }

        $intent = $this->classifyQuestion($question, $chunks, $score, $threshold);
        $isSystemQuestion = $intent === 'system';

        if ($isSystemQuestion) {
            $directAnswer = $this->directSystemAnswer($question, $user);
            if ($directAnswer !== null) {
                $knowledge->saveChat((int)$user['id'], (string)$user['role'], $question, $directAnswer, 'system');
                Response::json(['success' => true, 'answer' => $directAnswer, 'source_type' => 'system', 'sources' => []]);
            }
        }

        if (in_array($intent, ['system', 'document'], true) && $chunks !== [] && $score >= $threshold) {
            $answer = $this->localAnswer($question, $context, $chunks);
            $knowledge->saveChat((int)$user['id'], (string)$user['role'], $question, $answer, 'local');
            Response::json(['success' => true, 'answer' => $answer, 'source_type' => 'local', 'sources' => $this->sources($chunks)]);
        }

        if ($isSystemQuestion) {
            $answer = $this->systemAnswer($question, $context, $chunks);
            $knowledge->saveChat((int)$user['id'], (string)$user['role'], $question, $answer, 'system');
            Response::json(['success' => true, 'answer' => $answer, 'source_type' => 'system', 'sources' => $this->sources($chunks)]);
        }

        $hf = $this->huggingFaceAnswer($question, $settings);
        $source = $hf['answer'] !== null ? 'huggingface' : 'local';
        $answer = $hf['answer'] ?? $this->hfFallbackMessage((string)$hf['error']);
        if ($hf['answer'] === null) {
            $source = 'system';
        }
        $knowledge->saveChat((int)$user['id'], (string)$user['role'], $question, $answer, $source);
        Response::json(['success' => true, 'answer' => $answer, 'source_type' => $source, 'sources' => []]);
    }

    public function history(): void
    {
        $user = Auth::requireLogin();
        Response::json(['success' => true, 'history' => (new AiKnowledge($this->pdo))->history((int)$user['id'])]);
    }

    public function documents(): void
    {
        Auth::requireRole(['admin']);
        Response::json(['success' => true, 'documents' => (new AiKnowledge($this->pdo))->documents()]);
    }

    public function uploadDocument(): void
    {
        $user = Auth::requireRole(['admin']);
        if (empty($_FILES['document']) || !is_array($_FILES['document'])) {
            Response::json(['success' => false, 'message' => 'Document file is required'], 400);
        }

        $file = $_FILES['document'];
        if (($file['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK) {
            Response::json(['success' => false, 'message' => 'Upload failed'], 400);
        }

        $originalName = basename((string)$file['name']);
        $mime = (string)($file['type'] ?? '');
        $ext = strtolower(pathinfo($originalName, PATHINFO_EXTENSION));
        if (!in_array($ext, ['pdf', 'txt'], true)) {
            Response::json(['success' => false, 'message' => 'Only PDF and TXT files are supported'], 400);
        }

        $dir = dirname(__DIR__, 2) . '/storage/ai_documents';
        if (!is_dir($dir)) {
            mkdir($dir, 0775, true);
        }
        $stored = date('YmdHis') . '_' . bin2hex(random_bytes(5)) . '.' . $ext;
        $target = $dir . '/' . $stored;
        if (!move_uploaded_file((string)$file['tmp_name'], $target)) {
            Response::json(['success' => false, 'message' => 'Unable to store upload'], 500);
        }

        $text = $this->extractText($target, $ext);
        $chunks = $this->chunkText($text);
        $title = trim((string)($_POST['title'] ?? pathinfo($originalName, PATHINFO_FILENAME)));
        $docId = (new AiKnowledge($this->pdo))->createDocument([
            'title' => $title !== '' ? $title : $originalName,
            'original_filename' => $originalName,
            'stored_filename' => $stored,
            'mime_type' => $mime,
            'file_size' => (int)($file['size'] ?? 0),
            'uploaded_by' => (int)$user['id'],
        ], $chunks);

        (new AuditLog($this->pdo))->create((int)$user['id'], 'upload ai document', "Uploaded AI knowledge document {$docId}: {$originalName}");
        Response::json(['success' => true, 'message' => 'Document indexed', 'document_id' => $docId, 'chunks' => count($chunks)]);
    }

    public function settings(): void
    {
        $user = Auth::requireRole(['admin']);
        $settings = new Setting($this->pdo);
        if ($_SERVER['REQUEST_METHOD'] === 'GET') {
            Response::json(['success' => true, 'settings' => [
                'AI_HF_API_TOKEN' => $settings->get('AI_HF_API_TOKEN', '') ? '********' : '',
                'AI_HF_MODEL' => $settings->get('AI_HF_MODEL', 'openai/gpt-oss-120b:fastest'),
                'AI_LOCAL_THRESHOLD' => $settings->get('AI_LOCAL_THRESHOLD', '1'),
            ]]);
        }
        $data = Request::json();
        foreach (['AI_HF_API_TOKEN', 'AI_HF_MODEL', 'AI_LOCAL_THRESHOLD'] as $key) {
            if (array_key_exists($key, $data)) {
                $value = (string)$data[$key];
                if ($key === 'AI_HF_API_TOKEN' && $value === '********') {
                    continue;
                }
                $settings->upsert($key, $value);
            }
        }
        (new AuditLog($this->pdo))->create((int)$user['id'], 'update ai settings', 'Updated AI chat settings');
        Response::json(['success' => true, 'message' => 'AI settings updated']);
    }

    public function page(): void
    {
        Auth::pageRequireLogin(['admin']);
        \App\Core\View::render('pages/ai-knowledge', [
            'requiredRoles' => ['admin'],
            'pageTitle' => 'AI Knowledge',
            'activePage' => 'ai',
            'pageScripts' => ['public/assets/js/ai-knowledge.js?v=20260429-ai'],
        ]);
    }

    private function localAnswer(string $question, array $context, array $chunks): string
    {
        $parts = ["ตอบจากข้อมูลในระบบ SyncCare เป็นหลัก:"];
        if ($context !== []) {
            $parts[] = "ข้อมูลตามสิทธิ์ของคุณ:\n- " . implode("\n- ", array_slice($context, 0, 5));
        }
        $parts[] = "ข้อมูลจากเอกสารที่เกี่ยวข้อง:";
        foreach ($chunks as $chunk) {
            $parts[] = "- {$chunk['title']}: " . $this->shorten((string)$chunk['content'], 360);
        }
        $parts[] = "สรุป: " . $this->shorten($chunks[0]['content'] ?? implode(' ', $context), 420);
        return implode("\n\n", $parts);
    }

    private function systemAnswer(string $question, array $context, array $chunks): string
    {
        if ($context === [] && $chunks === []) {
            return 'ยังไม่พบข้อมูลในระบบที่เกี่ยวข้องกับคำถามนี้ครับ';
        }
        $answer = "พบข้อมูลที่เกี่ยวข้องตามสิทธิ์ของคุณครับ";
        if ($context !== []) {
            $answer .= "\n";
        }
        foreach (array_slice($context, 0, 4) as $line) {
            $answer .= "- {$line}\n";
        }
        if ($chunks !== []) {
            $answer .= "\nเอกสารที่เกี่ยวข้อง:\n";
            foreach ($chunks as $chunk) {
                $answer .= "- {$chunk['title']}: " . $this->shorten((string)$chunk['content'], 220) . "\n";
            }
        }
        return trim($answer);
    }

    private function directSystemAnswer(string $question, array $user): ?string
    {
        $q = mb_strtolower($question);
        $asksCount = $this->containsAny($q, ['กี่คน', 'กี่รายการ', 'กี่เครื่อง', 'กี่บัญชี', 'กี่แห่ง', 'จำนวน', 'ทั้งหมด', 'เท่าไร', 'เท่าไหร่', 'count', 'how many']);

        if ($asksCount && $this->containsAny($q, ['ผู้ป่วย', 'คนไข้', 'patient', 'patients'])) {
            [$where, $params] = Auth::patientWhere($user, 'p');
            $risk = $this->requestedRisk($q);
            $riskSql = $risk !== null ? ' AND p.risk_level = ?' : '';
            if ($risk !== null) {
                $params[] = $risk;
            }
            $stmt = $this->pdo->prepare("SELECT COUNT(*) FROM patients p WHERE {$where}{$riskSql}");
            $stmt->execute($params);
            $count = (int)$stmt->fetchColumn();
            $riskText = $risk !== null ? "ความเสี่ยง {$risk} " : '';
            return match ($user['role']) {
                'admin' => "มีผู้ป่วย{$riskText}ทั้งหมด {$count} คนในระบบครับ",
                'doctor' => "คุณมีผู้ป่วย{$riskText}ที่รับผิดชอบ {$count} คนครับ",
                'nurse' => "คุณมีผู้ป่วย{$riskText}ที่ได้รับมอบหมาย {$count} คนครับ",
                'patient' => $count > 0 ? 'บัญชีของคุณผูกกับข้อมูลผู้ป่วยของตัวเอง 1 รายการครับ' : 'ยังไม่พบข้อมูลผู้ป่วยที่ผูกกับบัญชีของคุณครับ',
                default => null,
            };
        }

        if ($asksCount && $this->containsAny($q, ['ผู้ใช้', 'user', 'users', 'บัญชี'])) {
            if ($user['role'] !== 'admin') {
                return 'ข้อมูลจำนวนผู้ใช้ทั้งหมดดูได้เฉพาะผู้ดูแลระบบครับ';
            }
            $count = (int)$this->pdo->query('SELECT COUNT(*) FROM users')->fetchColumn();
            return "มีผู้ใช้ทั้งหมด {$count} บัญชีในระบบครับ";
        }

        if ($asksCount && $this->containsAny($q, ['หมอ', 'แพทย์', 'doctor', 'doctors'])) {
            if ($user['role'] !== 'admin') {
                return 'ข้อมูลจำนวนหมอทั้งหมดดูได้เฉพาะผู้ดูแลระบบครับ';
            }
            $count = (int)$this->pdo->query("SELECT COUNT(*) FROM users WHERE role = 'doctor'")->fetchColumn();
            return "มีหมอทั้งหมด {$count} คนในระบบครับ";
        }

        if ($asksCount && $this->containsAny($q, ['พยาบาล', 'nurse', 'nurses'])) {
            if ($user['role'] !== 'admin') {
                return 'ข้อมูลจำนวนพยาบาลทั้งหมดดูได้เฉพาะผู้ดูแลระบบครับ';
            }
            $count = (int)$this->pdo->query("SELECT COUNT(*) FROM users WHERE role = 'nurse'")->fetchColumn();
            return "มีพยาบาลทั้งหมด {$count} คนในระบบครับ";
        }

        if ($asksCount && $this->containsAny($q, ['อุปกรณ์', 'device', 'devices', 'watch', 'นาฬิกา'])) {
            if ($user['role'] === 'admin') {
                $count = (int)$this->pdo->query('SELECT COUNT(*) FROM devices')->fetchColumn();
                return "มีอุปกรณ์ทั้งหมด {$count} เครื่องในระบบครับ";
            }
            [$where, $params] = Auth::patientWhere($user, 'p');
            $stmt = $this->pdo->prepare("SELECT COUNT(DISTINCT d.id)
                FROM devices d
                JOIN device_assignments da ON da.device_id = d.id AND da.status = 'active'
                JOIN patients p ON p.id = da.patient_id
                WHERE {$where}");
            $stmt->execute($params);
            $count = (int)$stmt->fetchColumn();
            return "มีอุปกรณ์ที่เกี่ยวข้องกับสิทธิ์ของคุณ {$count} เครื่องครับ";
        }

        if ($asksCount && $this->containsAny($q, ['alert', 'alerts', 'แจ้งเตือน', 'เตือน'])) {
            $statusClause = $this->containsAny($q, ['open', 'เปิด', 'ยังไม่']) ? " AND a.status = 'open'" : '';
            if ($user['role'] === 'admin') {
                $count = (int)$this->pdo->query("SELECT COUNT(*) FROM alerts a WHERE 1=1{$statusClause}")->fetchColumn();
                return $statusClause ? "มี alert ที่ยังเปิดอยู่ {$count} รายการครับ" : "มี alert ทั้งหมด {$count} รายการครับ";
            }
            [$where, $params] = Auth::patientWhere($user, 'p');
            $stmt = $this->pdo->prepare("SELECT COUNT(*)
                FROM alerts a
                JOIN patients p ON p.id = a.patient_id
                WHERE {$where}{$statusClause}");
            $stmt->execute($params);
            $count = (int)$stmt->fetchColumn();
            return $statusClause ? "มี alert ที่ยังเปิดอยู่ในขอบเขตสิทธิ์ของคุณ {$count} รายการครับ" : "มี alert ในขอบเขตสิทธิ์ของคุณ {$count} รายการครับ";
        }

        return null;
    }

    private function followUpAnswer(string $question, array $user, AiKnowledge $knowledge): ?string
    {
        $q = mb_strtolower($question);
        if (!$this->containsAny($q, ['มีใครบ้าง', 'ใครบ้าง', 'รายชื่อ', 'list', 'show them', 'who are they'])) {
            return null;
        }

        $entity = $this->entityFromQuestion($q);
        if ($entity === null) {
            foreach ($knowledge->history((int)$user['id'], 6) as $message) {
                if (($message['source_type'] ?? '') !== 'system') {
                    continue;
                }
                $entity = $this->entityFromQuestion(mb_strtolower((string)$message['question']));
                if ($entity !== null) {
                    break;
                }
            }
        }

        return match ($entity) {
            'users' => $this->listUsers($user),
            'doctors' => $this->listStaff($user, 'doctor'),
            'nurses' => $this->listStaff($user, 'nurse'),
            'patients' => $this->listPatientsForUser($user),
            'devices' => $this->listDevicesForUser($user),
            'alerts' => $this->listAlertsForUser($user),
            default => null,
        };
    }

    private function entityFromQuestion(string $question): ?string
    {
        if ($this->containsAny($question, ['ผู้ใช้', 'user', 'users', 'บัญชี'])) {
            return 'users';
        }
        if ($this->containsAny($question, ['หมอ', 'แพทย์', 'doctor', 'doctors'])) {
            return 'doctors';
        }
        if ($this->containsAny($question, ['พยาบาล', 'nurse', 'nurses']) && mb_strpos($question, 'โรงพยาบาล') === false) {
            return 'nurses';
        }
        if ($this->containsAny($question, ['ผู้ป่วย', 'คนไข้', 'patient', 'patients'])) {
            return 'patients';
        }
        if ($this->containsAny($question, ['อุปกรณ์', 'device', 'devices', 'watch', 'นาฬิกา'])) {
            return 'devices';
        }
        if ($this->containsAny($question, ['alert', 'alerts', 'แจ้งเตือน', 'เตือน'])) {
            return 'alerts';
        }
        return null;
    }

    private function listUsers(array $user): string
    {
        if ($user['role'] !== 'admin') {
            return 'รายชื่อผู้ใช้ทั้งหมดดูได้เฉพาะผู้ดูแลระบบครับ';
        }
        $rows = $this->pdo->query("SELECT full_name, email, role, status FROM users ORDER BY role, full_name LIMIT 20")->fetchAll();
        return $this->formatList('รายชื่อผู้ใช้ในระบบ', array_map(
            static fn($row) => "{$row['full_name']} ({$row['role']}, {$row['email']}, {$row['status']})",
            $rows
        ));
    }

    private function listStaff(array $user, string $role): string
    {
        if ($user['role'] !== 'admin') {
            return $role === 'doctor' ? 'รายชื่อหมอทั้งหมดดูได้เฉพาะผู้ดูแลระบบครับ' : 'รายชื่อพยาบาลทั้งหมดดูได้เฉพาะผู้ดูแลระบบครับ';
        }
        $stmt = $this->pdo->prepare("SELECT full_name, email, status FROM users WHERE role = ? ORDER BY full_name LIMIT 20");
        $stmt->execute([$role]);
        $label = $role === 'doctor' ? 'รายชื่อหมอในระบบ' : 'รายชื่อพยาบาลในระบบ';
        return $this->formatList($label, array_map(
            static fn($row) => "{$row['full_name']} ({$row['email']}, {$row['status']})",
            $stmt->fetchAll()
        ));
    }

    private function listPatientsForUser(array $user): string
    {
        [$where, $params] = Auth::patientWhere($user, 'p');
        $stmt = $this->pdo->prepare("SELECT p.full_name, p.patient_code, p.risk_level FROM patients p WHERE {$where} ORDER BY p.full_name LIMIT 20");
        $stmt->execute($params);
        return $this->formatList('รายชื่อผู้ป่วยตามสิทธิ์ของคุณ', array_map(
            static fn($row) => "{$row['full_name']} ({$row['patient_code']}, risk {$row['risk_level']})",
            $stmt->fetchAll()
        ));
    }

    private function listDevicesForUser(array $user): string
    {
        if ($user['role'] === 'admin') {
            $rows = $this->pdo->query("SELECT device_name, mac_address, status, battery_level FROM devices ORDER BY device_name LIMIT 20")->fetchAll();
        } else {
            [$where, $params] = Auth::patientWhere($user, 'p');
            $stmt = $this->pdo->prepare("SELECT d.device_name, d.mac_address, d.status, d.battery_level
                FROM devices d
                JOIN device_assignments da ON da.device_id = d.id AND da.status = 'active'
                JOIN patients p ON p.id = da.patient_id
                WHERE {$where}
                ORDER BY d.device_name
                LIMIT 20");
            $stmt->execute($params);
            $rows = $stmt->fetchAll();
        }
        return $this->formatList('รายชื่ออุปกรณ์ตามสิทธิ์ของคุณ', array_map(
            static fn($row) => "{$row['device_name']} ({$row['mac_address']}, {$row['status']}, battery {$row['battery_level']}%)",
            $rows
        ));
    }

    private function listAlertsForUser(array $user): string
    {
        if ($user['role'] === 'admin') {
            $rows = $this->pdo->query("SELECT a.alert_type, a.severity, a.status, COALESCE(p.full_name, 'System') AS patient_name FROM alerts a LEFT JOIN patients p ON p.id = a.patient_id ORDER BY a.created_at DESC LIMIT 20")->fetchAll();
        } else {
            [$where, $params] = Auth::patientWhere($user, 'p');
            $stmt = $this->pdo->prepare("SELECT a.alert_type, a.severity, a.status, p.full_name AS patient_name
                FROM alerts a
                JOIN patients p ON p.id = a.patient_id
                WHERE {$where}
                ORDER BY a.created_at DESC
                LIMIT 20");
            $stmt->execute($params);
            $rows = $stmt->fetchAll();
        }
        return $this->formatList('รายการ alert ตามสิทธิ์ของคุณ', array_map(
            static fn($row) => "{$row['patient_name']}: {$row['alert_type']} ({$row['severity']}, {$row['status']})",
            $rows
        ));
    }

    private function formatList(string $title, array $items): string
    {
        if ($items === []) {
            return "{$title}: ยังไม่มีข้อมูลครับ";
        }
        return $title . "\n- " . implode("\n- ", $items);
    }

    private function requestedRisk(string $question): ?string
    {
        if ($this->containsAny($question, ['red', 'แดง', 'สูง', 'high risk', 'critical'])) {
            return 'red';
        }
        if ($this->containsAny($question, ['yellow', 'เหลือง', 'ปานกลาง', 'moderate'])) {
            return 'yellow';
        }
        if ($this->containsAny($question, ['green', 'เขียว', 'ต่ำ', 'low risk', 'ปกติ'])) {
            return 'green';
        }
        return null;
    }

    private function containsAny(string $text, array $terms): bool
    {
        foreach ($terms as $term) {
            if (mb_strpos($text, mb_strtolower($term)) !== false) {
                return true;
            }
        }
        return false;
    }

    private function huggingFaceAnswer(string $question, Setting $settings): array
    {
        $token = (string)$settings->get('AI_HF_API_TOKEN', '');
        $model = trim((string)$settings->get('AI_HF_MODEL', 'openai/gpt-oss-120b:fastest'));
        if ($token === '') {
            return ['answer' => null, 'error' => 'missing_token'];
        }
        if ($model === '') {
            return ['answer' => null, 'error' => 'missing_model'];
        }
        if (!function_exists('curl_init')) {
            return ['answer' => null, 'error' => 'curl_missing'];
        }

        $ch = curl_init('https://router.huggingface.co/v1/chat/completions');
        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_POST => true,
            CURLOPT_CONNECTTIMEOUT => 10,
            CURLOPT_TIMEOUT => 120,
            CURLOPT_HTTPHEADER => ['Authorization: Bearer ' . $token, 'Content-Type: application/json'],
            CURLOPT_POSTFIELDS => json_encode([
                'model' => $model,
                'messages' => [
                    ['role' => 'system', 'content' => 'You are SyncCare assistant. Answer in Thai when the user asks Thai. Be concise, helpful, and safe. Do not invent private SyncCare data.'],
                    ['role' => 'user', 'content' => $question],
                ],
                'temperature' => 0.3,
                'max_tokens' => 320,
            ], JSON_UNESCAPED_UNICODE),
        ]);
        $raw = curl_exec($ch);
        $curlError = curl_error($ch);
        $status = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);
        if ($raw === false) {
            return ['answer' => null, 'error' => $curlError !== '' ? 'curl_error: ' . $curlError : 'curl_error'];
        }
        if ($status >= 400) {
            $decodedError = json_decode((string)$raw, true);
            $message = $decodedError['error']['message'] ?? $decodedError['error'] ?? $decodedError['message'] ?? $this->shorten((string)$raw, 160);
            return ['answer' => null, 'error' => "hf_http_{$status}: {$message}"];
        }
        $decoded = json_decode((string)$raw, true);
        if (isset($decoded['choices'][0]['message']['content'])) {
            return ['answer' => trim((string)$decoded['choices'][0]['message']['content']), 'error' => null];
        }
        if (isset($decoded['choices'][0]['text'])) {
            return ['answer' => trim((string)$decoded['choices'][0]['text']), 'error' => null];
        }
        return ['answer' => null, 'error' => 'unexpected_response'];
    }

    private function hfFallbackMessage(string $error): string
    {
        return match (true) {
            $error === 'missing_token' => 'คำถามนี้อยู่นอกเหนือจากข้อมูลในระบบ SyncCare และยังไม่ได้ตั้งค่า Hugging Face API Token ครับ',
            $error === 'missing_model' => 'ยังไม่ได้ตั้งค่า Hugging Face model ครับ',
            $error === 'curl_missing' => 'PHP ยังไม่ได้เปิดใช้งาน cURL extension จึงเรียก Hugging Face Router ไม่ได้ครับ',
            str_starts_with($error, 'hf_http_401') || str_starts_with($error, 'hf_http_403') => 'Hugging Face token ใช้ไม่ได้หรือไม่มีสิทธิ์เรียก model นี้ครับ',
            str_starts_with($error, 'hf_http_404') => 'ไม่พบ model บน Hugging Face Router หรือ model นี้ยังไม่รองรับ endpoint ที่ตั้งไว้ครับ',
            str_starts_with($error, 'hf_http_429') => 'Hugging Face ถูกจำกัดการใช้งานชั่วคราว กรุณาลองใหม่ภายหลังครับ',
            str_starts_with($error, 'hf_http_') => 'เรียก Hugging Face Router ไม่สำเร็จ: ' . $error,
            str_starts_with($error, 'curl_error') => 'เชื่อมต่อ Hugging Face Router ไม่สำเร็จ: ' . $error,
            default => 'Hugging Face Router ตอบกลับในรูปแบบที่ระบบยังอ่านไม่ได้ครับ',
        };
    }

    private function classifyQuestion(string $question, array $chunks, int $score, int $threshold): string
    {
        $q = mb_strtolower($question);
        if ($this->looksExternalRecommendation($q)) {
            return 'external';
        }
        if ($this->looksSystemQuestion($q)) {
            return 'system';
        }
        if ($chunks !== [] && $score >= $threshold) {
            return 'document';
        }
        return 'external';
    }

    private function looksSystemQuestion(string $question): bool
    {
        $q = mb_strtolower($question);
        $systemPhrases = [
            'syncare','dashboard','vital','spo2','heart rate','temperature','device','devices','alert','alerts','risk','watch',
            'ในระบบ','ข้อมูลระบบ','ผู้ป่วย','คนไข้','ชีพจร','ออกซิเจน','อุณหภูมิ','แบต','อุปกรณ์','หมอ','แพทย์','พยาบาล','ผู้ใช้','บัญชี',
            'doctor','doctors','nurse','nurses','patient','patients'
        ];
        foreach ($systemPhrases as $term) {
            if (in_array($term, ['พยาบาล', 'nurse', 'nurses'], true) && mb_strpos($q, 'โรงพยาบาล') !== false) {
                continue;
            }
            if ($this->termMatch($q, $term)) {
                return true;
            }
        }
        return false;
    }

    private function looksExternalRecommendation(string $question): bool
    {
        if (!$this->containsAny($question, ['แนะนำ', 'หา', 'ค้นหา', 'recommend', 'suggest'])) {
            return false;
        }
        return $this->containsAny($question, ['ร้านอาหาร', 'โรงพยาบาล', 'คลินิก', 'ที่เที่ยว', 'โรงแรม', 'คาเฟ่', 'ยา', 'แพทย์ใกล้ฉัน', 'หมอใกล้ฉัน']);
    }

    private function termMatch(string $text, string $term): bool
    {
        if (preg_match('/^[a-z0-9 _-]+$/i', $term)) {
            return (bool)preg_match('/\b' . preg_quote($term, '/') . '\b/i', $text);
        }
        return mb_strpos($text, $term) !== false;
    }

    private function sources(array $chunks): array
    {
        return array_map(static fn($row) => ['title' => $row['title'], 'score' => $row['score']], $chunks);
    }

    private function extractText(string $path, string $ext): string
    {
        $raw = file_get_contents($path);
        if ($raw === false) {
            return '';
        }
        if ($ext === 'txt') {
            return trim($raw);
        }
        // Best-effort PDF extraction without external dependencies. Text PDFs work; scanned PDFs need OCR outside MVP.
        $text = preg_replace('/\s+/', ' ', $raw) ?? '';
        preg_match_all('/\(([^()]*)\)\s*T[Jj]/', $text, $matches);
        $joined = implode(' ', $matches[1] ?? []);
        $joined = stripcslashes($joined);
        return trim(preg_replace('/[^\P{C}\n\t]+/u', ' ', $joined) ?? '');
    }

    private function chunkText(string $text): array
    {
        $text = trim(preg_replace('/\s+/u', ' ', $text) ?? '');
        if ($text === '') {
            return [];
        }
        $chunks = [];
        $length = mb_strlen($text);
        for ($offset = 0; $offset < $length; $offset += 1200) {
            $chunk = trim(mb_substr($text, $offset, 1400));
            if (mb_strlen($chunk) > 80) {
                $chunks[] = $chunk;
            }
        }
        return $chunks;
    }

    private function shorten(string $text, int $limit): string
    {
        $text = trim(preg_replace('/\s+/u', ' ', $text) ?? '');
        return mb_strlen($text) > $limit ? mb_substr($text, 0, $limit) . '...' : $text;
    }
}
