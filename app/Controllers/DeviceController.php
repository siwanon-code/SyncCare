<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Request;
use App\Core\Response;
use App\Models\AuditLog;
use App\Models\Device;
use App\Models\Setting;

final class DeviceController extends Controller
{
    public function index(): void
    {
        $user = Auth::requireLogin();
        Response::json(['success' => true, 'devices' => (new Device($this->pdo))->accessible($user)]);
    }

    public function register(): void
    {
        $this->requireDeviceKey();
        $data = Request::json();
        $mac = strtoupper(trim((string)($data['mac_address'] ?? '')));
        if ($mac === '') {
            Response::json(['success' => false, 'message' => 'mac_address is required'], 400);
        }
        $connection = in_array(($data['connection_type'] ?? 'wifi'), ['wifi', 'bluetooth'], true) ? $data['connection_type'] : 'wifi';
        $device = (new Device($this->pdo))->register($mac, trim((string)($data['device_name'] ?? 'SyncCare Watch')), trim((string)($data['firmware_version'] ?? '1.0.0')), $connection);
        (new AuditLog($this->pdo))->create(null, 'register device', "Registered or refreshed device {$mac}");
        Response::json(['success' => true, 'message' => 'Device registered successfully', 'device' => $device]);
    }

    private function requireDeviceKey(): void
    {
        $headers = function_exists('getallheaders') ? getallheaders() : [];
        $provided = '';
        foreach ($headers as $name => $value) {
            if (strtolower($name) === 'x-device-key') {
                $provided = trim((string)$value);
                break;
            }
        }
        $expected = (new Setting($this->pdo))->get('DEVICE_API_KEY', 'synccare-device-key-2026');
        if ($provided === '' || !hash_equals((string)$expected, $provided)) {
            Response::json(['success' => false, 'message' => 'Unauthorized device key'], 401);
        }
    }
}
