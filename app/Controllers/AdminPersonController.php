<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Request;
use App\Core\Response;
use App\Models\AdminPerson;

final class AdminPersonController extends Controller
{
    public function users(): void
    {
        $admin = Auth::requireRole(['admin']);
        $model = new AdminPerson($this->pdo);
        if ($_SERVER['REQUEST_METHOD'] === 'GET') {
            Response::json(['success' => true, 'users' => $model->listUsers($_GET)]);
        }
        $data = Request::json();
        if (($data['action'] ?? '') === 'update') {
            $model->updateGenericUser((int)($data['id'] ?? 0), $data, (int)$admin['id']);
            Response::json(['success' => true, 'message' => 'User updated']);
        }
        Response::json(['success' => false, 'message' => 'Method not allowed'], 405);
    }

    public function patients(): void
    {
        $user = Auth::requireLogin();
        $model = new AdminPerson($this->pdo);
        if ($_SERVER['REQUEST_METHOD'] === 'GET') {
            if ($user['role'] !== 'admin') {
                Response::json(['success' => true, 'patients' => (new \App\Models\Patient($this->pdo))->accessible($user)]);
            }
            if (!empty($_GET['id'])) {
                $patient = $model->patientForEdit((int)$_GET['id']);
                if (!$patient) {
                    Response::json(['success' => false, 'message' => 'Patient not found'], 404);
                }
                Response::json(['success' => true, 'patient' => $patient]);
            }
            Response::json(['success' => true, 'patients' => $model->listPatients($_GET)]);
        }
        $admin = Auth::requireRole(['admin']);
        $data = Request::json();
        $action = $data['action'] ?? '';
        if ($action === 'deactivate') {
            $model->deactivateUser((int)($data['user_id'] ?? 0), (int)$admin['id']);
            Response::json(['success' => true, 'message' => 'Patient deactivated']);
        }
        if (!empty($data['id'])) {
            $model->updatePatient((int)$data['id'], $data, (int)$admin['id']);
            Response::json(['success' => true, 'message' => 'Patient updated']);
        }
        $model->createPatient($data, (int)$admin['id']);
        Response::json(['success' => true, 'message' => 'Patient created']);
    }

    public function doctors(): void
    {
        $this->staff('doctor');
    }

    public function nurses(): void
    {
        $this->staff('nurse');
    }

    public function assignCareTeam(): void
    {
        $admin = Auth::requireRole(['admin']);
        $data = Request::json();
        (new AdminPerson($this->pdo))->assignCareTeam(
            (int)($data['patient_id'] ?? 0),
            !empty($data['doctor_id']) ? (int)$data['doctor_id'] : null,
            !empty($data['nurse_id']) ? (int)$data['nurse_id'] : null,
            (int)$admin['id']
        );
        Response::json(['success' => true, 'message' => 'Care team assigned']);
    }

    public function resetPassword(): void
    {
        $admin = Auth::requireRole(['admin']);
        $data = Request::json();
        (new AdminPerson($this->pdo))->resetPassword((int)($data['user_id'] ?? 0), (string)($data['new_password'] ?? ''), (int)$admin['id']);
        Response::json(['success' => true, 'message' => 'Password reset']);
    }

    public function deactivateUser(): void
    {
        $admin = Auth::requireRole(['admin']);
        $data = Request::json();
        (new AdminPerson($this->pdo))->deactivateUser((int)($data['user_id'] ?? 0), (int)$admin['id']);
        Response::json(['success' => true, 'message' => 'User deactivated']);
    }

    private function staff(string $type): void
    {
        Auth::requireRole(['admin']);
        $model = new AdminPerson($this->pdo);
        if ($_SERVER['REQUEST_METHOD'] === 'GET') {
            if (!empty($_GET['user_id'])) {
                $staff = $model->staffForEdit($type, (int)$_GET['user_id']);
                if (!$staff) {
                    Response::json(['success' => false, 'message' => ucfirst($type) . ' not found'], 404);
                }
                Response::json(['success' => true, $type => $staff]);
            }
            Response::json(['success' => true, $type . 's' => $model->listStaff($type, $_GET)]);
        }
        $admin = Auth::requireRole(['admin']);
        $data = Request::json();
        if (($data['action'] ?? '') === 'deactivate') {
            $model->deactivateUser((int)($data['user_id'] ?? 0), (int)$admin['id']);
            Response::json(['success' => true, 'message' => ucfirst($type) . ' deactivated']);
        }
        if (!empty($data['user_id'])) {
            $model->updateStaff((int)$data['user_id'], $data, $type, (int)$admin['id']);
            Response::json(['success' => true, 'message' => ucfirst($type) . ' updated']);
        }
        $model->createStaff($data, $type, (int)$admin['id']);
        Response::json(['success' => true, 'message' => ucfirst($type) . ' created']);
    }
}
