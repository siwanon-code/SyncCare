<?php
require_once dirname(__DIR__, 2) . '/api/helpers.php';
require_once dirname(__DIR__, 2) . '/api/db.php';
$preUser = pageRequireLogin();
$requestedPatientId = (int)($_GET['patient_id'] ?? 0);
if ($requestedPatientId > 0) {
    requirePatientAccess($pdo, $preUser, $requestedPatientId);
}
$pageTitle='Patient Detail'; $activePage=($preUser['role'] === 'patient' ? 'health' : 'patients'); $pageScripts=['public/assets/js/dashboard.js']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php';
?>
<section class="app-page-hero patients-hero"><div><span class="eyebrow">Patient Record</span><h2>Patient Detail</h2><p>Review patient profile, latest vital signs, trends, alerts and recent device data.</p></div></section>
<div class="card-soft mb-4" id="patientDetail"></div>
<section class="chart-grid">
  <article class="card-soft"><h3>Heart Rate</h3><canvas id="heartChart"></canvas></article>
  <article class="card-soft"><h3>SpO2</h3><canvas id="spo2Chart"></canvas></article>
  <article class="card-soft"><h3>Temperature</h3><canvas id="tempChart"></canvas></article>
  <article class="card-soft"><h3>Activity</h3><canvas id="activityChart"></canvas></article>
</section>
<section class="lower-grid"><article class="card-soft"><h3>Alert History</h3><div id="alertsList"></div></article><article class="card-soft recent-log"><h3>Recent Data Log</h3><div class="table-responsive"><table class="table"><tbody id="recentLogBody"></tbody></table></div></article></section>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
