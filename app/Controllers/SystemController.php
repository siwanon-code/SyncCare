<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Request;
use App\Core\Response;
use App\Models\AuditLog;
use App\Models\Setting;

final class SystemController extends Controller
{
    public function auditLogs(): void
    {
        Auth::requireRole(['admin']);
        [$fromDate, $toDate] = $this->auditDateRange();
        Response::json(['success' => true, 'logs' => (new AuditLog($this->pdo))->filtered($fromDate, $toDate, 200)]);
    }

    public function auditLogsPdf(): void
    {
        $user = Auth::requireRole(['admin']);
        [$fromDate, $toDate, $label] = $this->auditDateRange(true);
        $logs = (new AuditLog($this->pdo))->filtered($fromDate, $toDate, 1000);

        (new AuditLog($this->pdo))->create((int)$user['id'], 'export audit logs', "Exported audit logs PDF: {$label}");

        $pdf = $this->buildAuditLogPdf($logs, $label);
        $fileDate = date('Ymd_His');
        header('Content-Type: application/pdf');
        header("Content-Disposition: attachment; filename=\"synccare-audit-logs-{$fileDate}.pdf\"");
        header('Content-Length: ' . strlen($pdf));
        echo $pdf;
        exit;
    }

    public function settings(): void
    {
        $user = Auth::requireRole(['admin']);
        $settings = new Setting($this->pdo);
        if ($_SERVER['REQUEST_METHOD'] === 'GET') {
            Response::json(['success' => true, 'settings' => $settings->all()]);
        }
        $data = Request::json();
        $key = trim((string)($data['setting_key'] ?? ''));
        if ($key === '') {
            Response::json(['success' => false, 'message' => 'setting_key is required'], 400);
        }
        $settings->upsert($key, (string)($data['setting_value'] ?? ''));
        (new AuditLog($this->pdo))->create((int)$user['id'], $key === 'DEVICE_API_KEY' ? 'update DEVICE_API_KEY' : 'update system settings', "Updated setting {$key}");
        Response::json(['success' => true, 'message' => 'Setting updated']);
    }

    private function auditDateRange(bool $withLabel = false): array
    {
        $scope = (string)($_GET['scope'] ?? 'all');
        $fromDate = null;
        $toDate = null;
        $label = 'All logs';

        if ($scope === 'date') {
            $date = $this->validDate((string)($_GET['date'] ?? ''));
            if ($date === null) {
                Response::json(['success' => false, 'message' => 'Invalid date'], 400);
            }
            $fromDate = $date;
            $toDate = $date;
            $label = "Date {$date}";
        } elseif ($scope === 'month') {
            $month = (string)($_GET['month'] ?? '');
            if (!preg_match('/^\d{4}-\d{2}$/', $month)) {
                Response::json(['success' => false, 'message' => 'Invalid month'], 400);
            }
            $firstDay = $month . '-01';
            if ($this->validDate($firstDay) === null) {
                Response::json(['success' => false, 'message' => 'Invalid month'], 400);
            }
            $fromDate = $firstDay;
            $toDate = date('Y-m-t', strtotime($firstDay));
            $label = "Month {$month}";
        } elseif ($scope === 'year') {
            $year = (string)($_GET['year'] ?? '');
            if (!preg_match('/^\d{4}$/', $year)) {
                Response::json(['success' => false, 'message' => 'Invalid year'], 400);
            }
            $fromDate = $year . '-01-01';
            $toDate = $year . '-12-31';
            $label = "Year {$year}";
        } elseif ($scope !== 'all') {
            Response::json(['success' => false, 'message' => 'Invalid export scope'], 400);
        }

        return $withLabel ? [$fromDate, $toDate, $label] : [$fromDate, $toDate];
    }

    private function validDate(string $date): ?string
    {
        $dt = \DateTime::createFromFormat('Y-m-d', $date);
        return $dt && $dt->format('Y-m-d') === $date ? $date : null;
    }

    private function buildAuditLogPdf(array $logs, string $label): string
    {
        $pages = [];
        $lines = [
            'SyncCare Audit Logs',
            'Export scope: ' . $label,
            'Generated at: ' . date('Y-m-d H:i:s'),
            'Total rows: ' . count($logs),
            '',
        ];

        foreach ($logs as $log) {
            $line = sprintf(
                '%s | %s | %s | %s | %s | %s',
                (string)($log['created_at'] ?? ''),
                (string)($log['full_name'] ?? 'System'),
                (string)($log['role'] ?? ''),
                (string)($log['action'] ?? ''),
                (string)($log['description'] ?? ''),
                (string)($log['ip_address'] ?? '')
            );
            foreach ($this->wrapPdfLine($line, 105) as $wrapped) {
                $lines[] = $wrapped;
            }
            $lines[] = '';
        }

        if (count($logs) === 0) {
            $lines[] = 'No audit logs found for this scope.';
        }

        $current = [];
        foreach ($lines as $line) {
            if (count($current) >= 46) {
                $pages[] = $current;
                $current = [];
            }
            $current[] = $line;
        }
        if ($current !== []) {
            $pages[] = $current;
        }

        return $this->renderSimplePdf($pages);
    }

    private function wrapPdfLine(string $line, int $length): array
    {
        $line = preg_replace('/[^\x20-\x7E]/', '?', $line) ?? '';
        return explode("\n", wordwrap($line, $length, "\n", true));
    }

    private function renderSimplePdf(array $pages): string
    {
        $objects = [];
        $pageRefs = [];
        $nextObject = 3;

        foreach ($pages as $index => $lines) {
            $contentObject = $nextObject++;
            $pageObject = $nextObject++;
            $pageRefs[] = "{$pageObject} 0 R";
            $objects[$pageObject] = "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 1 0 R >> >> /Contents {$contentObject} 0 R >>";

            $stream = "BT\n/F1 10 Tf\n50 800 Td\n12 TL\n";
            foreach ($lines as $line) {
                $stream .= '(' . $this->pdfText($line) . ") Tj\nT*\n";
            }
            $stream .= 'ET';
            $objects[$contentObject] = "<< /Length " . strlen($stream) . " >>\nstream\n{$stream}\nendstream";
        }

        $objects[1] = '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>';
        $objects[2] = '<< /Type /Pages /Kids [' . implode(' ', $pageRefs) . '] /Count ' . count($pageRefs) . ' >>';
        $catalogObject = $nextObject;
        $objects[$catalogObject] = '<< /Type /Catalog /Pages 2 0 R >>';
        ksort($objects);

        $pdf = "%PDF-1.4\n";
        $offsets = [0];
        foreach ($objects as $number => $body) {
            $offsets[$number] = strlen($pdf);
            $pdf .= "{$number} 0 obj\n{$body}\nendobj\n";
        }

        $xrefOffset = strlen($pdf);
        $pdf .= "xref\n0 " . (count($objects) + 1) . "\n0000000000 65535 f \n";
        for ($i = 1; $i <= count($objects); $i++) {
            $pdf .= sprintf("%010d 00000 n \n", $offsets[$i] ?? 0);
        }
        $pdf .= "trailer\n<< /Size " . (count($objects) + 1) . " /Root {$catalogObject} 0 R >>\nstartxref\n{$xrefOffset}\n%%EOF";
        return $pdf;
    }

    private function pdfText(string $text): string
    {
        $text = preg_replace('/[^\x20-\x7E]/', '?', $text) ?? '';
        return str_replace(['\\', '(', ')'], ['\\\\', '\\(', '\\)'], $text);
    }
}
