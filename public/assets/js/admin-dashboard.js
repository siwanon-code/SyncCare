let adminPatients = [];
let adminDashboardData = {};
let selectedPatientId = null;

function adminStat(label, value, icon, tone = 'blue') {
  return `<article class="card-soft admin-stat-card tone-${tone}">
    <span><i class="bi ${icon}"></i></span>
    <div><small>${label}</small><strong>${value}</strong></div>
  </article>`;
}

function renderAdminSummary(data) {
  const counts = data.counts || {};
  const sys = data.system_counts || {};
  document.getElementById('adminSummary').innerHTML = [
    adminStat('Patients', counts.patients ?? 0, 'bi-people', 'blue'),
    adminStat('Users', sys.users ?? 0, 'bi-person-gear', 'blue'),
    adminStat('Doctors', sys.doctors ?? 0, 'bi-person-vcard', 'green'),
    adminStat('Nurses', sys.nurses ?? 0, 'bi-person-hearts', 'green'),
    adminStat('Devices', sys.devices ?? 0, 'bi-smartwatch', 'blue'),
    adminStat('Assigned', sys.assigned_devices ?? 0, 'bi-link-45deg', 'green'),
    adminStat('Unassigned', sys.unassigned_devices ?? 0, 'bi-box-seam', 'yellow'),
    adminStat('Offline', sys.offline_devices ?? 0, 'bi-wifi-off', 'red'),
    adminStat('Open Alerts', counts.open_alerts ?? 0, 'bi-bell', (counts.open_alerts ?? 0) > 0 ? 'red' : 'green'),
    adminStat('Red Risk', counts.red ?? 0, 'bi-exclamation-triangle', (counts.red ?? 0) > 0 ? 'red' : 'green')
  ].join('');
}

function renderAdminPatientList() {
  const q = (document.getElementById('adminPatientSearch')?.value || '').toLowerCase();
  const risk = document.getElementById('adminRiskFilter')?.value || '';
  const rows = adminPatients.filter(patient => {
    const matchesSearch = !q || String(patient.full_name || '').toLowerCase().includes(q) || String(patient.patient_code || '').toLowerCase().includes(q);
    const matchesRisk = !risk || patient.risk_level === risk;
    return matchesSearch && matchesRisk;
  });

  document.getElementById('adminPatientList').innerHTML = rows.length ? rows.map(patient => `
    <button class="admin-patient-row ${Number(patient.id) === Number(selectedPatientId) ? 'active' : ''}" type="button" data-patient-id="${patient.id}">
      <span class="avatar-mini">${esc(String(patient.full_name || '').split(' ').map(x => x[0]).join('').slice(0, 2) || 'P')}</span>
      <span class="patient-row-main">
        <strong>${esc(patient.full_name)}</strong>
        <small>${esc(patient.patient_code || '')} - ${esc(patient.device_name || 'No device')}</small>
      </span>
      <span class="status-pill ${riskClass(patient.risk_level)}">${esc(patient.risk_level || 'green')}</span>
    </button>
  `).join('') : '<div class="empty-state"><i class="bi bi-search"></i><strong>No patients found</strong><span>Try another search or risk filter.</span></div>';

  document.querySelectorAll('[data-patient-id]').forEach(btn => {
    btn.addEventListener('click', () => selectAdminPatient(Number(btn.dataset.patientId)));
  });
}

function renderAdminAlerts(data) {
  const rows = data.alerts || [];
  document.getElementById('adminAlertsList').innerHTML = rows.length ? rows.slice(0, 10).map(alert => `
    <div class="alert-item">
      <span class="status-pill ${riskClass(alert.severity)}">${esc(alert.severity)}</span>
      <strong>${esc(alert.patient_name || 'System')}</strong>
      <span>${esc(alert.message || '')}</span>
      <small>${esc(alert.status || '')} - ${fmtTime(alert.created_at)}</small>
    </div>
  `).join('') : '<p class="muted">No alerts.</p>';
}

function renderAdminAudit(data) {
  const rows = data.audit_logs || [];
  document.getElementById('adminAuditLogs').innerHTML = rows.length ? rows.map(log => `
    <div class="alert-item">
      <strong>${esc(log.action || '')}</strong>
      <small>${esc(log.full_name || 'System')} - ${fmtTime(log.created_at)}</small>
      <span>${esc(log.description || '')}</span>
    </div>
  `).join('') : '<p class="muted">No audit logs.</p>';
}

function renderAdminDeviceStatus(data) {
  const sys = data.system_counts || {};
  document.getElementById('adminDeviceStatus').innerHTML = `
    <div class="device-status-bars">
      <div><span>Assigned</span><strong>${sys.assigned_devices ?? 0}</strong></div>
      <div><span>Unassigned</span><strong>${sys.unassigned_devices ?? 0}</strong></div>
      <div><span>Offline</span><strong>${sys.offline_devices ?? 0}</strong></div>
    </div>
    <a class="btn btn-outline-primary w-100 mt-3" href="assign-device.php"><i class="bi bi-link-45deg"></i> Assign Device</a>
  `;
}

function renderSelectedSummary(detail) {
  const p = detail.patient || {};
  const d = detail.device || {};
  const v = detail.latest_vitals || {};
  document.getElementById('adminSelectedProfile').href = p.id ? `patient-detail.php?patient_id=${p.id}` : 'patients.php';
  document.getElementById('adminSelectedPatient').classList.remove('empty-state');
  document.getElementById('adminSelectedPatient').innerHTML = `
    <div class="admin-selected-head">
      <span class="avatar-xl">${esc(String(p.full_name || '').split(' ').map(x => x[0]).join('').slice(0, 2) || 'P')}</span>
      <div>
        <h3>${esc(p.full_name || '--')}</h3>
        <p>${esc(p.patient_code || '')} - ${esc(p.gender || '')}, ${p.age || '--'} Years</p>
        <span class="status-pill ${riskClass(p.risk_level)}">${esc(p.risk_level || 'green')}</span>
      </div>
    </div>
    <div class="admin-vital-mini-grid">
      <div><span>Heart Rate</span><strong>${v.heart_rate ?? '--'} bpm</strong></div>
      <div><span>SpO2</span><strong>${v.spo2 ?? '--'}%</strong></div>
      <div><span>Temperature</span><strong>${v.temperature ?? '--'} C</strong></div>
      <div><span>Battery</span><strong>${d.battery_level ?? v.battery_level ?? '--'}%</strong></div>
      <div><span>Device</span><strong>${esc(d.device_name || 'Unassigned')}</strong></div>
      <div><span>Last Seen</span><strong>${fmtTime(d.last_seen || v.recorded_at)}</strong></div>
    </div>
    <div class="admin-care-row">
      <span><i class="bi bi-person-vcard"></i> ${esc(p.doctor_name || 'No doctor')}</span>
      <span><i class="bi bi-person-hearts"></i> ${esc(p.nurse_name || 'No nurse')}</span>
      <span><i class="bi bi-person-heart"></i> ${esc(p.caregiver_name || 'No caregiver')}</span>
    </div>
  `;
}

function normalStatus(row) {
  if (!row) return 'No data';
  const hr = Number(row.heart_rate);
  const spo2 = Number(row.spo2);
  const temp = Number(row.temperature);
  if (hr < 50 || hr > 120 || spo2 < 90 || temp > 38) return 'Critical';
  if ((hr >= 50 && hr <= 59) || (hr >= 101 && hr <= 120) || (spo2 >= 90 && spo2 <= 94) || (temp >= 37.6 && temp <= 38)) return 'Review';
  return 'Normal';
}

function renderPatientOperations(detail) {
  const p = detail.patient || {};
  const d = detail.device || {};
  const v = detail.latest_vitals || {};
  const alerts = detail.alerts || [];
  const logs = detail.recent_log || [];
  const openAlerts = alerts.filter(alert => alert.status === 'open').length;
  const deviceConnected = Boolean(d.last_seen);
  document.getElementById('adminOpsMeta').textContent = p.full_name || 'Selected patient';
  document.getElementById('adminPatientOperations').classList.remove('empty-state');
  document.getElementById('adminPatientOperations').innerHTML = `
    <div class="ops-status-grid">
      <div class="ops-tile ${deviceConnected ? 'ok' : 'warn'}"><i class="bi ${deviceConnected ? 'bi-wifi' : 'bi-wifi-off'}"></i><span>Device</span><strong>${deviceConnected ? 'Online' : 'Offline'}</strong></div>
      <div class="ops-tile ${(d.battery_level ?? v.battery_level ?? 0) >= 20 ? 'ok' : 'warn'}"><i class="bi bi-battery-charging"></i><span>Battery</span><strong>${d.battery_level ?? v.battery_level ?? '--'}%</strong></div>
      <div class="ops-tile ${openAlerts ? 'danger' : 'ok'}"><i class="bi bi-bell"></i><span>Open Alerts</span><strong>${openAlerts}</strong></div>
      <div class="ops-tile ${normalStatus(v) === 'Normal' ? 'ok' : normalStatus(v) === 'Review' ? 'warn' : 'danger'}"><i class="bi bi-activity"></i><span>Vitals</span><strong>${normalStatus(v)}</strong></div>
    </div>
    <div class="ops-actions">
      <a class="btn btn-outline-primary" href="patient-detail.php?patient_id=${p.id}"><i class="bi bi-person-vcard"></i> Profile</a>
      <a class="btn btn-outline-primary" href="reports.php?patient_id=${p.id}"><i class="bi bi-clipboard-data"></i> Report</a>
      <a class="btn btn-outline-primary" href="assign-device.php"><i class="bi bi-smartwatch"></i> Device</a>
      <a class="btn btn-outline-primary" href="telemedicine.php"><i class="bi bi-camera-video"></i> Telemedicine</a>
    </div>
    <div class="ops-log">
      <div class="section-title"><span>Recent Data Log</span><span class="muted">${logs.length} rows</span></div>
      ${logs.length ? `<div class="ops-log-list">${logs.slice(0, 5).map(row => `<div>
        <span>${fmtTime(row.recorded_at)}</span>
        <strong>HR ${row.heart_rate ?? '--'} / SpO2 ${row.spo2 ?? '--'}% / ${row.temperature ?? '--'} C</strong>
        <em class="${normalStatus(row).toLowerCase()}">${normalStatus(row)}</em>
      </div>`).join('')}</div>` : '<p class="muted">No recent data.</p>'}
    </div>
  `;
}

async function selectAdminPatient(patientId) {
  selectedPatientId = patientId;
  renderAdminPatientList();
  document.getElementById('adminSelectedPatient').innerHTML = '<div class="empty-state"><i class="bi bi-arrow-repeat"></i><strong>Loading patient...</strong></div>';
  const detail = await apiGet(`api/dashboard.php?patient_id=${patientId}`);
  if (!detail.success) {
    showToast(detail.message || 'Cannot load patient detail', 'danger');
    return;
  }
  renderSelectedSummary(detail);
  renderPatientOperations(detail);
}

async function loadAdminDashboard() {
  const res = await apiGet(window.SyncCareDashboardApi);
  if (!res.success) {
    if (res.message === 'Authentication required') location.href = 'login.php';
    else document.querySelector('.content-wrap').innerHTML = '<div class="card-soft"><h2>Permission denied</h2></div>';
    return;
  }

  adminDashboardData = res.data || {};
  adminPatients = adminDashboardData.patients || [];
  renderAdminSummary(adminDashboardData);
  renderAdminPatientList();
  renderAdminAlerts(adminDashboardData);
  renderAdminAudit(adminDashboardData);
  renderAdminDeviceStatus(adminDashboardData);

  if (!selectedPatientId && adminPatients.length) {
    selectAdminPatient(Number(adminPatients[0].id));
  }
}

document.addEventListener('DOMContentLoaded', () => {
  document.getElementById('adminPatientSearch')?.addEventListener('input', renderAdminPatientList);
  document.getElementById('adminRiskFilter')?.addEventListener('change', renderAdminPatientList);
  loadAdminDashboard();
  setInterval(loadAdminDashboard, 10000);
});
