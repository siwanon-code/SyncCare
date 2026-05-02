<?php require __DIR__ . '/../layout/layout_top.php'; ?>
<script>window.SyncCareDashboardApi = <?= json_encode($dashboardApi) ?>;</script>

<section class="nurse-command-hero">
  <div>
    <span class="eyebrow">Nurse Dashboard</span>
    <h2>Remote Monitoring Station</h2>
    <p>Assigned patient surveillance, alert triage, live vitals, device warnings and telemedicine coordination.</p>
  </div>
  <div class="doctor-hero-actions">
    <a class="btn btn-light" href="patients.php"><i class="bi bi-people"></i> Assigned Patients</a>
    <a class="btn btn-warning" href="alerts.php"><i class="bi bi-bell"></i> Triage Alerts</a>
    <a class="btn btn-success" href="patient-notes.php"><i class="bi bi-journal-medical"></i> Monitoring Notes</a>
  </div>
</section>

<section class="doctor-summary-grid" id="nurseSummary"></section>

<section class="doctor-main-grid">
  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Alert Triage Queue</span><a href="alerts.php">View All</a></div>
    <div id="nurseTriageQueue" class="doctor-scroll-panel"></div>
  </article>

  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Battery / Connection Warnings</span><a href="devices.php">Devices</a></div>
    <div id="nurseDeviceWarnings" class="doctor-scroll-panel"></div>
  </article>
</section>

<section class="card-soft nurse-live-panel">
  <div class="section-title"><span>Live Monitoring Grid</span><span class="muted">Refreshes every 5 seconds</span></div>
  <div class="doctor-filter-row">
    <input class="form-control" id="nursePatientSearch" placeholder="Search patient, code, vitals...">
    <select class="form-select" id="nurseRiskFilter">
      <option value="">All Risk</option>
      <option value="red">Red</option>
      <option value="yellow">Yellow</option>
      <option value="green">Green</option>
    </select>
  </div>
  <div id="nurseLiveGrid" class="nurse-live-grid"></div>
</section>

<section class="doctor-review-grid">
  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Risk Patient List</span><a href="reports.php">Reports</a></div>
    <div id="nurseRiskPatients" class="doctor-patient-list"></div>
  </article>

  <article class="card-soft doctor-panel doctor-selected-panel">
    <div class="section-title"><span>Selected Patient Monitoring</span><a id="nurseSelectedProfile" href="patients.php">Open Profile</a></div>
    <div id="nurseSelectedPatient"></div>
  </article>
</section>

<section class="doctor-bottom-grid">
  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Monitoring Notes</span><a href="patient-notes.php">Add Note</a></div>
    <div id="nurseMonitoringNotes" class="doctor-note-list"></div>
  </article>
  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Escalation Actions</span><a href="alerts.php">Alerts</a></div>
    <div id="nurseEscalationActions" class="doctor-action-list"></div>
  </article>
  <article class="card-soft doctor-panel">
    <div class="section-title"><span>Telemedicine Coordination</span><a href="telemedicine.php">View All</a></div>
    <div id="nurseTelemedicine" class="doctor-scroll-panel"></div>
  </article>
</section>

<?php require __DIR__ . '/../layout/layout_bottom.php'; ?>
