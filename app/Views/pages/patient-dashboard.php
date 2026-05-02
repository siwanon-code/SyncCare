<?php require __DIR__ . '/../layout/layout_top.php'; ?>
<script>window.SyncCareDashboardApi = <?= json_encode($dashboardApi) ?>;</script>

<section class="patient-dashboard-title">
  <div>
    <h2>SyncCare Watch Dashboard</h2>
    <p>Wearable Health Monitoring &amp; Telemedicine</p>
  </div>
</section>

<section class="patient-overview-grid">
  <article class="card-soft patient-device-overview">
    <div class="section-title"><span>Device Overview</span><span class="status-dot-label"><i></i> Connected</span></div>
    <img src="public/assets/images/watch-placeholder.svg" alt="SyncCare Watch" class="patient-watch-img">
    <div class="metric-line">
      <div>
        <strong id="deviceName">SyncCare Watch</strong>
        <p class="muted mb-0">Battery: <span id="deviceBattery">--%</span></p>
      </div>
      <a href="devices.php">View Details <i class="bi bi-chevron-right"></i></a>
    </div>
  </article>

  <article class="card-soft patient-summary-card">
    <div class="section-title"><span>Patient Summary</span></div>
    <div class="patient-summary-main">
      <span class="avatar-xl" id="patientInitials">--</span>
      <div>
        <h2 id="patientName">Loading</h2>
        <p id="patientMeta" class="muted mb-2">--</p>
        <span class="patient-id-pill">ID: <span id="patientCode">--</span></span>
      </div>
    </div>
    <dl class="patient-summary-list">
      <div><dt><i class="bi bi-clock"></i> Last Sync</dt><dd id="lastSync">--</dd></div>
      <div><dt><i class="bi bi-person"></i> Assigned To</dt><dd id="doctorName">--</dd></div>
      <div><dt><i class="bi bi-people"></i> Nurse</dt><dd id="nurseName">--</dd></div>
      <div><dt><i class="bi bi-person-heart"></i> Caregiver</dt><dd id="caregiverName">--</dd></div>
    </dl>
    <a class="card-link-row" id="profileLink" href="patient-detail.php">View Full Profile <i class="bi bi-chevron-right"></i></a>
  </article>

  <article class="card-soft patient-risk-card risk-card" id="riskCard">
    <div class="section-title"><span>Health Risk Status</span></div>
    <div class="risk-main">
      <i class="bi bi-shield-check risk-icon"></i>
      <div>
        <p class="mb-1">Risk Level</p>
        <h2 id="riskLevel">--</h2>
        <h3 id="riskText">Loading</h3>
      </div>
    </div>
    <p class="muted text-center" id="riskDescription">All vitals are within normal range.</p>
    <a class="card-link-row" href="reports.php">View Risk Assessment <i class="bi bi-chevron-right"></i></a>
  </article>
</section>

<section class="patient-vitals-grid" id="patientVitalCards"></section>

<section class="patient-chart-grid">
  <article class="card-soft patient-chart-card"><div class="chart-card-title"><span><i class="bi bi-heart"></i> Heart Rate Trend (bpm)</span><strong id="heartNow">-- bpm</strong></div><canvas id="patientHeartChart"></canvas></article>
  <article class="card-soft patient-chart-card"><div class="chart-card-title"><span><i class="bi bi-droplet"></i> SpO2 Trend (%)</span><strong id="spo2Now">--%</strong></div><canvas id="patientSpo2Chart"></canvas></article>
  <article class="card-soft patient-chart-card"><div class="chart-card-title"><span><i class="bi bi-thermometer-half"></i> Temperature Trend (&deg;C)</span><strong id="tempNow">--&deg;C</strong></div><canvas id="patientTempChart"></canvas></article>
  <article class="card-soft patient-chart-card"><div class="chart-card-title"><span><i class="bi bi-person-walking"></i> Motion / Activity</span><strong id="motionNow">--</strong></div><canvas id="patientActivityChart"></canvas></article>
</section>

<section class="patient-bottom-grid">
  <article class="card-soft">
    <div class="section-title"><span>Alerts &amp; Notifications</span><a href="alerts.php">View All</a></div>
    <div id="patientAlerts" class="scroll-panel"></div>
  </article>

  <article class="card-soft">
    <div class="section-title"><span>Telemedicine / Remote Consultation</span><a href="telemedicine.php">View All</a></div>
    <div id="patientTelemedicine"></div>
  </article>

  <article class="card-soft patient-log-card">
    <div class="section-title"><span>Recent Data Log</span><a href="reports.php">View Full Report</a></div>
    <div class="table-responsive">
      <table class="table align-middle">
        <thead><tr><th>Time</th><th>Heart Rate</th><th>SpO2</th><th>Temp</th><th>Status</th></tr></thead>
        <tbody id="patientRecentLog"></tbody>
      </table>
    </div>
  </article>
</section>

<?php require __DIR__ . '/../layout/layout_bottom.php'; ?>
