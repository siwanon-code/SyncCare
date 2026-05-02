<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Response;
use App\Models\AuditLog;
use App\Models\Dashboard;
use App\Models\Setting;

final class DashboardController extends Controller
{
    public function patient(): void
    {
        $user = Auth::requireRole(['patient']);
        Response::json(['success' => true, 'dashboard' => 'patient', 'data' => (new Dashboard($this->pdo))->scoped($user, 'user_id')]);
    }

    public function nurse(): void
    {
        $user = Auth::requireRole(['nurse']);
        $data = (new Dashboard($this->pdo))->scoped($user, 'nurse_id');
        $data['battery_warnings'] = array_values(array_filter($data['patients'], static fn($p) => (int)($p['battery_level'] ?? 100) < 20));
        Response::json(['success' => true, 'dashboard' => 'nurse', 'data' => $data]);
    }

    public function doctor(): void
    {
        $user = Auth::requireRole(['doctor']);
        $data = (new Dashboard($this->pdo))->scoped($user, 'doctor_id');
        $data['medical_alerts'] = array_values(array_filter($data['alerts'], static fn($a) => in_array($a['alert_type'], ['heart_rate', 'spo2', 'temperature', 'fall'], true)));
        Response::json(['success' => true, 'dashboard' => 'doctor', 'data' => $data]);
    }

    public function admin(): void
    {
        Auth::requireRole(['admin']);
        $dashboard = new Dashboard($this->pdo);
        $data = $dashboard->scoped(['id' => 0, 'role' => 'admin'], 'all');
        $data['system_counts'] = $dashboard->systemCounts();
        $data['audit_logs'] = (new AuditLog($this->pdo))->latest(10);
        $data['settings'] = (new Setting($this->pdo))->all();
        Response::json(['success' => true, 'dashboard' => 'admin', 'data' => $data]);
    }
}
