<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Auth;
use App\Core\Controller;
use App\Core\Response;
use App\Core\View;

final class PageController extends Controller
{
    public function dashboardRouter(): void
    {
        $user = Auth::pageRequireLogin();
        $target = match ($user['role']) {
            'patient' => 'patient-dashboard.php',
            'nurse' => 'nurse-dashboard.php',
            'doctor' => 'doctor-dashboard.php',
            'admin' => 'admin-dashboard.php',
            default => 'login.php',
        };
        Response::redirect($target);
    }

    public function roleDashboard(string $role): void
    {
        Auth::pageRequireLogin([$role]);
        if ($role === 'patient') {
            View::render('pages/patient-dashboard', [
                'requiredRoles' => ['patient'],
                'pageTitle' => 'Patient Dashboard',
                'activePage' => 'dashboard',
                'pageScripts' => ['public/assets/js/patient-dashboard.js?v=20260428-webrtc'],
                'dashboardApi' => 'api/dashboards/patient_dashboard.php',
            ]);
            return;
        }

        if ($role === 'admin') {
            View::render('pages/admin-dashboard', [
                'requiredRoles' => ['admin'],
                'pageTitle' => 'Admin Dashboard',
                'activePage' => 'dashboard',
                'pageScripts' => ['public/assets/js/admin-dashboard.js?v=20260429-admin-ops'],
                'dashboardApi' => 'api/dashboards/admin_dashboard.php',
            ]);
            return;
        }

        if ($role === 'doctor') {
            View::render('pages/doctor-dashboard', [
                'requiredRoles' => ['doctor'],
                'pageTitle' => 'Doctor Dashboard',
                'activePage' => 'dashboard',
                'pageScripts' => ['public/assets/js/doctor-dashboard.js?v=20260429-doctor'],
                'dashboardApi' => 'api/dashboards/doctor_dashboard.php',
            ]);
            return;
        }

        if ($role === 'nurse') {
            View::render('pages/nurse-dashboard', [
                'requiredRoles' => ['nurse'],
                'pageTitle' => 'Nurse Dashboard',
                'activePage' => 'dashboard',
                'pageScripts' => ['public/assets/js/nurse-dashboard.js?v=20260429-nurse'],
                'dashboardApi' => 'api/dashboards/nurse_dashboard.php',
            ]);
            return;
        }

        $config = [
            'patient' => ['My Dashboard', 'patient-hero', 'Patient Dashboard', 'Your health overview', 'Personal vitals, watch status, care team, alerts and telemedicine sessions.', 'api/dashboards/patient_dashboard.php'],
            'nurse' => ['Nurse Dashboard', 'nurse-hero', 'Nurse Dashboard', 'Assigned patient monitoring', 'Live vitals, open alerts, battery warnings and escalation workflow.', 'api/dashboards/nurse_dashboard.php'],
            'doctor' => ['Doctor Dashboard', 'doctor-hero', 'Doctor Dashboard', 'Clinical review workspace', 'Medical alerts, risk assessment, trends, reports and telemedicine care.', 'api/dashboards/doctor_dashboard.php'],
        ][$role];

        View::render('pages/role-dashboard', [
            'requiredRoles' => [$role],
            'pageTitle' => $config[0],
            'activePage' => 'dashboard',
            'pageScripts' => ['public/assets/js/role-dashboard.js'],
            'heroClass' => $config[1],
            'heroEyebrow' => $config[2],
            'heroTitle' => $config[3],
            'heroText' => $config[4],
            'dashboardApi' => $config[5],
        ]);
    }
}
