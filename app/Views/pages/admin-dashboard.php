<?php require __DIR__ . '/../layout/layout_top.php'; ?>
<script>window.SyncCareDashboardApi = <?= json_encode($dashboardApi) ?>;</script>

<section class="admin-command-hero">
  <div>
    <span class="eyebrow">System Command Center</span>
    <h2>Admin Dashboard</h2>
    <p>Overview users, patients, devices, alerts and select any patient to inspect live health data.</p>
  </div>
  <div class="admin-command-actions">
    <a class="btn btn-light" href="patient-form.php"><i class="bi bi-person-plus"></i> Add Patient</a>
    <a class="btn btn-light" href="doctor-form.php"><i class="bi bi-person-plus-fill"></i> Add Doctor</a>
    <a class="btn btn-light" href="nurse-form.php"><i class="bi bi-person-plus"></i> Add Nurse</a>
  </div>
</section>

<section class="admin-summary-grid" id="adminSummary"></section>

<section class="admin-command-layout">
  <article class="card-soft admin-patient-explorer">
    <div class="section-title">
      <span>Patients Overview</span>
      <a href="patients.php">Manage Patients</a>
    </div>
    <div class="admin-explorer-tools">
      <input id="adminPatientSearch" class="form-control" type="search" placeholder="Search patient name or code">
      <select id="adminRiskFilter" class="form-select">
        <option value="">All risks</option>
        <option value="green">Green</option>
        <option value="yellow">Yellow</option>
        <option value="red">Red</option>
      </select>
    </div>
    <div class="admin-patient-list" id="adminPatientList"></div>
  </article>

  <article class="card-soft admin-patient-detail">
    <div class="section-title">
      <span>Selected Patient</span>
      <a id="adminSelectedProfile" href="patients.php">Open Profile</a>
    </div>
    <div id="adminSelectedPatient" class="admin-selected-patient empty-state">
      <i class="bi bi-person-vcard"></i>
      <strong>Select a patient</strong>
      <span>Choose a patient from the left panel to view details.</span>
    </div>
  </article>
</section>

<section class="admin-detail-layout">
  <article class="card-soft admin-operations-panel">
    <div class="section-title"><span>Patient Operations</span><span class="muted" id="adminOpsMeta">No patient selected</span></div>
    <div id="adminPatientOperations" class="admin-patient-ops empty-state">
      <i class="bi bi-clipboard2-pulse"></i>
      <strong>Select a patient</strong>
      <span>Operational summary will appear here.</span>
    </div>
  </article>

  <article class="card-soft">
    <div class="section-title"><span>Open Alerts</span><a href="alerts.php">View All</a></div>
    <div id="adminAlertsList" class="scroll-panel"></div>
  </article>
</section>

<section class="admin-operations-grid">
  <article class="card-soft">
    <div class="section-title"><span>Recent Audit Logs</span><a href="audit-logs.php">Audit Logs</a></div>
    <div id="adminAuditLogs" class="scroll-panel"></div>
  </article>
  <article class="card-soft">
    <div class="section-title"><span>Device Assignment Status</span><a href="devices.php">Devices</a></div>
    <div id="adminDeviceStatus" class="scroll-panel"></div>
  </article>
</section>

<?php require __DIR__ . '/../layout/layout_bottom.php'; ?>
