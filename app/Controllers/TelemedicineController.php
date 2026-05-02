<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Request;
use App\Core\Response;
use App\Models\AuditLog;
use App\Models\Telemedicine;

final class TelemedicineController extends Controller
{
    public function sessions(): void
    {
        $user = Auth::requireLogin();
        $telemedicine = new Telemedicine($this->pdo);

        if (Request::method() === 'GET') {
            Response::json(['success' => true, 'sessions' => $telemedicine->sessionsFor($user)]);
        }

        $data = Request::json();
        $action = (string)($data['action'] ?? 'create');

        try {
            if ($action === 'create') {
                $id = $telemedicine->createSession($user, $data);
                (new AuditLog($this->pdo))->create((int)$user['id'], 'create telemedicine session', "Created telemedicine session {$id}");
                Response::json(['success' => true, 'message' => 'Session created', 'session_id' => $id]);
            }

            $sessionId = (int)($data['session_id'] ?? 0);
            if ($sessionId <= 0 || !$telemedicine->canAccessSession($user, $sessionId)) {
                Response::json(['success' => false, 'message' => 'Permission denied'], 403);
            }
            if (!in_array($action, ['start', 'complete', 'cancel'], true)) {
                Response::json(['success' => false, 'message' => 'Invalid action'], 400);
            }
            if ($action !== 'start' && ($user['role'] === 'patient' || $user['role'] === 'nurse')) {
                Response::json(['success' => false, 'message' => 'Permission denied'], 403);
            }

            $status = ['start' => 'active', 'complete' => 'completed', 'cancel' => 'cancelled'][$action];
            $telemedicine->updateStatus($sessionId, $status);
            (new AuditLog($this->pdo))->create((int)$user['id'], "{$action} telemedicine session", "Updated telemedicine session {$sessionId} to {$status}");
            Response::json(['success' => true, 'message' => 'Session updated']);
        } catch (\RuntimeException $e) {
            Response::json(['success' => false, 'message' => $e->getMessage()], $e->getCode() === 403 ? 403 : 400);
        } catch (\InvalidArgumentException $e) {
            Response::json(['success' => false, 'message' => $e->getMessage()], 400);
        }
    }

    public function signal(): void
    {
        $user = Auth::requireLogin();
        $telemedicine = new Telemedicine($this->pdo);

        if (Request::method() === 'GET') {
            $sessionId = (int)($_GET['session_id'] ?? 0);
            $afterId = (int)($_GET['after_id'] ?? 0);
            if ($sessionId <= 0 || !$telemedicine->canAccessSession($user, $sessionId)) {
                Response::json(['success' => false, 'message' => 'Permission denied'], 403);
            }
            Response::json(['success' => true, 'signals' => $telemedicine->signalsAfter($sessionId, $afterId, (int)$user['id'])]);
        }

        $data = Request::json();
        $sessionId = (int)($data['session_id'] ?? 0);
        if ($sessionId <= 0 || !$telemedicine->canAccessSession($user, $sessionId)) {
            Response::json(['success' => false, 'message' => 'Permission denied'], 403);
        }

        $action = (string)($data['action'] ?? 'signal');
        if ($action === 'clear') {
            if (!in_array($user['role'], ['admin', 'doctor'], true)) {
                Response::json(['success' => false, 'message' => 'Permission denied'], 403);
            }
            $telemedicine->clearSignals($sessionId);
            Response::json(['success' => true, 'message' => 'Signals cleared']);
        }

        try {
            $type = (string)($data['type'] ?? '');
            $payload = $data['payload'] ?? [];
            if (!is_array($payload)) {
                Response::json(['success' => false, 'message' => 'Invalid signal payload'], 400);
            }
            $id = $telemedicine->addSignal($sessionId, (int)$user['id'], $type, $payload);
            Response::json(['success' => true, 'signal_id' => $id]);
        } catch (\InvalidArgumentException $e) {
            Response::json(['success' => false, 'message' => $e->getMessage()], 400);
        }
    }

    public function incoming(): void
    {
        $user = Auth::requireLogin();
        Response::json(['success' => true, 'calls' => (new Telemedicine($this->pdo))->incomingCalls($user)]);
    }

    public function roomPage(): void
    {
        $user = Auth::pageRequireLogin();
        $sessionId = (int)($_GET['session_id'] ?? 0);
        $telemedicine = new Telemedicine($this->pdo);
        $session = $telemedicine->findSession($sessionId);
        if (!$session || !$telemedicine->canAccessSessionRow($user, $session)) {
            http_response_code(403);
            echo 'Permission denied';
            exit;
        }

        \App\Core\View::render('pages/telemedicine-room', [
            'requiredRoles' => ['patient', 'nurse', 'doctor', 'admin'],
            'pageTitle' => 'Telemedicine Room',
            'activePage' => 'telemedicine',
            'pageScripts' => ['public/assets/js/telemedicine-room.js?v=20260428-callnotify'],
            'session' => $session,
        ]);
    }
}
