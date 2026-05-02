<?php require __DIR__ . '/../layout/layout_top.php'; ?>
<script>window.SyncCareDashboardApi = <?= json_encode($dashboardApi) ?>;</script>

<section class="doctor-command-hero">
  <div>
    <span class="eyebrow">Doctor Dashboard</span>
    <h2>Clinical Review Workspace</h2>
    <p>Medical alerts, patient risk, vital trends, clinical review and telemedicine sessions for your assigned patients.</p>
  </div>
  <div class="doctor-hero-actions">
    <a class="btn btn-light" href="patients.php"><i class="bi bi-people"></i> My Patients</a>
    <a class="btn btn-warning" href="alerts.php"><i class="bi bi-exclamation-triangle"></i> Medical Alerts</a>
    <a class="btn btn-success" href="telemedicine.php"><i class="bi bi-camera-video"></i> Telemedicine</a>
  </div>
</section>

<section class="doctor-summary-grid" id="doctorSummary"></section>

<section class="doctor-main-grid">
  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Medical Alert Queue</span><a href="alerts.php">View All</a></div>
    <div id="medicalAlertQueue" class="doctor-scroll-panel"></div>
  </article>

  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Risk Overview</span><a href="reports.php">Reports</a></div>
    <div class="doctor-risk-layout">
      <canvas id="doctorRiskChart"></canvas>
      <div id="riskBreakdown" class="risk-breakdown"></div>
    </div>
  </article>
</section>

<section class="doctor-review-grid">
  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Patient Clinical Review</span><span class="muted">Assigned patients</span></div>
    <div class="doctor-filter-row">
      <input class="form-control" id="doctorPatientSearch" placeholder="Search patient, code, risk...">
      <select class="form-select" id="doctorRiskFilter">
        <option value="">All Risk</option>
        <option value="red">Red</option>
        <option value="yellow">Yellow</option>
        <option value="green">Green</option>
      </select>
    </div>
    <div id="doctorPatientList" class="doctor-patient-list"></div>
  </article>

  <article class="card-soft doctor-panel doctor-selected-panel">
    <div class="section-title"><span>Selected Patient</span><a id="doctorSelectedProfile" href="patients.php">Open Profile</a></div>
    <div id="doctorSelectedPatient"></div>
  </article>
</section>

<section class="doctor-chart-grid">
  <article class="card-soft doctor-chart-card"><div class="chart-card-title"><span><i class="bi bi-heart-pulse"></i> Heart Rate</span><strong id="doctorHeartNow">-- bpm</strong></div><canvas id="doctorHeartChart"></canvas></article>
  <article class="card-soft doctor-chart-card"><div class="chart-card-title"><span><i class="bi bi-droplet"></i> SpO2</span><strong id="doctorSpo2Now">--%</strong></div><canvas id="doctorSpo2Chart"></canvas></article>
  <article class="card-soft doctor-chart-card"><div class="chart-card-title"><span><i class="bi bi-thermometer-half"></i> Temperature</span><strong id="doctorTempNow">--&deg;C</strong></div><canvas id="doctorTempChart"></canvas></article>
  <article class="card-soft doctor-chart-card"><div class="chart-card-title"><span><i class="bi bi-person-walking"></i> Activity</span><strong id="doctorMotionNow">--</strong></div><canvas id="doctorActivityChart"></canvas></article>
</section>

<section class="doctor-bottom-grid">
  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Clinical Notes</span><a href="patient-notes.php">Manage Notes</a></div>
    <div id="doctorClinicalNotes" class="doctor-note-list"></div>
  </article>
  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Risk Assessment Actions</span><a href="reports.php">Risk Reports</a></div>
    <div id="doctorRiskActions" class="doctor-action-list"></div>
  </article>
  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Telemedicine Sessions</span><a href="telemedicine.php">View All</a></div>
    <div id="doctorTelemedicine" class="doctor-scroll-panel"></div>
  </article>
</section>

<?php require __DIR__ . '/../layout/layout_bottom.php'; ?>
