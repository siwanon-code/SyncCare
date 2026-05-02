<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Response;
use App\Models\Patient;

final class PatientController extends Controller
{
    public function index(): void
    {
        $user = Auth::requireRole(['admin', 'doctor', 'nurse']);
        Response::json(['success' => true, 'patients' => (new Patient($this->pdo))->accessible($user)]);
    }
}
