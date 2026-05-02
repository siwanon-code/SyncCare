<script>window.SyncCareDashboardApi = <?= json_encode($dashboardApi) ?>;</script>
<section class="admin-actions d-none" id="adminQuickActions">
  <a class="btn btn-primary" href="patient-form.php"><i class="bi bi-person-plus"></i> Add Patient</a>
  <a class="btn btn-primary" href="doctor-form.php"><i class="bi bi-person-plus-fill"></i> Add Doctor</a>
  <a class="btn btn-primary" href="nurse-form.php"><i class="bi bi-person-plus"></i> Add Nurse</a>
  <a class="btn btn-outline-primary" href="devices.php"><i class="bi bi-smartwatch"></i> Add Devices</a>
  <a class="btn btn-outline-primary" href="assign-device.php"><i class="bi bi-link-45deg"></i> Assign Device</a>
</section>
<section class="stat-grid" id="roleStats"></section>
<section class="dashboard-grid">
  <article class="card-soft patient-card"><div class="section-title"><span id="primaryTitle">Primary Patient</span><a id="primaryLink" href="patients.php">Open</a></div><div id="primaryPatient" class="card-scroll"></div></article>
  <article class="card-soft device-card"><div class="section-title"><span>Smart Watch</span><a href="devices.php">View</a></div><img src="public/assets/images/watch-placeholder.svg" alt="SyncCare watch" class="watch-img"><div id="roleDevice"></div></article>
  <article class="card-soft risk-card" id="riskCard"><div class="section-title"><span>Risk Status</span><a href="reports.php">Reports</a></div><i class="bi bi-shield-check risk-icon"></i><h2 id="riskLevel">--</h2><p id="riskText">Loading</p></article>
</section>
<section class="vital-grid" id="vitalCards"></section>
<section class="chart-grid">
  <article class="card-soft"><h3>Heart Rate Trend</h3><canvas id="heartChart"></canvas></article>
  <article class="card-soft"><h3>SpO2 Trend</h3><canvas id="spo2Chart"></canvas></article>
  <article class="card-soft"><h3>Temperature Trend</h3><canvas id="tempChart"></canvas></article>
  <article class="card-soft"><h3>Motion / Activity</h3><canvas id="activityChart"></canvas></article>
</section>
<section class="lower-grid">
  <article class="card-soft"><div class="section-title"><span>Scoped Patients</span><a href="patients.php">Patients</a></div><div id="rolePatients" class="scroll-panel"></div></article>
  <article class="card-soft"><div class="section-title"><span>Alerts</span><a href="alerts.php">Alerts</a></div><div id="alertsList" class="scroll-panel"></div></article>
  <article class="card-soft recent-log"><div class="section-title"><span>Telemedicine / Audit</span><a href="telemedicine.php">Open</a></div><div id="roleExtra" class="scroll-panel"></div></article>
</section>
