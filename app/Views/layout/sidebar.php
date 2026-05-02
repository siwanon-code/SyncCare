<?php
$role = $currentUser['role'] ?? '';
$menusByRole = [
    'patient' => [
        ['patient-dashboard.php', 'My Dashboard', 'bi-speedometer2', 'dashboard'],
        ['patient-detail.php', 'My Health Data', 'bi-heart-pulse', 'health'],
        ['alerts.php', 'My Alerts', 'bi-bell', 'alerts'],
        ['reports.php', 'My Reports', 'bi-clipboard-data', 'reports'],
        ['telemedicine.php', 'My Telemedicine', 'bi-camera-video', 'telemedicine'],
        ['settings.php', 'My Profile', 'bi-person-circle', 'settings'],
        ['logout.php', 'Logout', 'bi-box-arrow-right', 'logout'],
    ],
    'nurse' => [
        ['nurse-dashboard.php', 'Nurse Dashboard', 'bi-speedometer2', 'dashboard'],
        ['patients.php', 'Assigned Patients', 'bi-people', 'patients'],
        ['live-monitoring.php', 'Live Monitoring', 'bi-broadcast-pin', 'live'],
        ['alerts.php', 'Alerts', 'bi-bell', 'alerts'],
        ['reports.php', 'Reports', 'bi-clipboard-data', 'reports'],
        ['telemedicine.php', 'Telemedicine', 'bi-camera-video', 'telemedicine'],
        ['patient-notes.php', 'Monitoring Notes', 'bi-journal-medical', 'notes'],
        ['graphrag_demo.php', 'GraphRAG CDSS', 'bi-diagram-3', 'cdss'],
        ['settings.php', 'My Profile', 'bi-person-circle', 'settings'],
        ['logout.php', 'Logout', 'bi-box-arrow-right', 'logout'],
    ],
    'doctor' => [
        ['doctor-dashboard.php', 'Doctor Dashboard', 'bi-speedometer2', 'dashboard'],
        ['patients.php', 'My Patients', 'bi-people', 'patients'],
        ['alerts.php', 'Medical Alerts', 'bi-exclamation-triangle', 'alerts'],
        ['reports.php', 'Reports', 'bi-clipboard-data', 'reports'],
        ['telemedicine.php', 'Telemedicine', 'bi-camera-video', 'telemedicine'],
        ['patient-notes.php', 'Clinical Notes', 'bi-journal-medical', 'notes'],
        ['reports.php', 'Risk Assessment', 'bi-shield-check', 'risk'],
        ['graphrag_demo.php', 'GraphRAG CDSS', 'bi-diagram-3', 'cdss'],
        ['settings.php', 'My Profile', 'bi-person-circle', 'settings'],
        ['logout.php', 'Logout', 'bi-box-arrow-right', 'logout'],
    ],
    'admin' => [
        ['admin-dashboard.php', 'Admin Dashboard', 'bi-speedometer2', 'dashboard'],
        ['users.php', 'Users', 'bi-person-gear', 'users'],
        ['patients.php', 'Patients', 'bi-people', 'patients'],
        ['doctors.php', 'Doctors', 'bi-person-vcard', 'doctors'],
        ['nurses.php', 'Nurses', 'bi-person-hearts', 'nurses'],
        ['devices.php', 'Devices', 'bi-smartwatch', 'devices'],
        ['alerts.php', 'Alerts', 'bi-bell', 'alerts'],
        ['reports.php', 'Reports', 'bi-clipboard-data', 'reports'],
        ['telemedicine.php', 'Telemedicine Overview', 'bi-camera-video', 'telemedicine'],
        ['audit-logs.php', 'Audit Logs', 'bi-card-list', 'audit'],
        ['ai-knowledge.php', 'AI Knowledge', 'bi-stars', 'ai'],
        ['graphrag_demo.php', 'GraphRAG CDSS', 'bi-diagram-3', 'cdss'],
        ['settings.php', 'System Settings', 'bi-gear', 'settings'],
        ['logout.php', 'Logout', 'bi-box-arrow-right', 'logout'],
    ],
];
$menu = $menusByRole[$role] ?? [['dashboard.php', 'Dashboard', 'bi-speedometer2', 'dashboard']];
?>
<aside class="sidebar">
  <a class="brand" href="dashboard.php"><i class="bi bi-heart-pulse-fill"></i><span>SyncCare Watch</span></a>
  <nav class="nav flex-column sidebar-nav">
    <?php foreach ($menu as $item): ?>
      <a class="nav-link <?= $activePage === $item[3] ? 'active' : '' ?>" href="<?= e($item[0]) ?>">
        <i class="bi <?= e($item[2]) ?>"></i><span><?= e($item[1]) ?></span>
      </a>
    <?php endforeach; ?>
  </nav>
  <div class="system-status">
    <span class="pulse-dot"></span>
    <div><strong>System Status</strong><small>All Systems Operational</small></div>
  </div>
  <div class="sidebar-version">&copy; 2026 SyncCare v1.0.0</div>
</aside>
<nav class="mobile-nav">
  <?php foreach (array_slice($menu, 0, 5) as $item): ?>
    <a class="<?= $activePage === $item[3] ? 'active' : '' ?>" href="<?= e($item[0]) ?>"><i class="bi <?= e($item[2]) ?>"></i><span><?= e($item[1]) ?></span></a>
  <?php endforeach; ?>
</nav>
