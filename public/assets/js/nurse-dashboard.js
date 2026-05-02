let nurseData = {};
let nurseSelectedPatientId = null;

function nurseInitials(name) {
  return String(name || '').split(' ').filter(Boolean).map(x => x[0]).join('').slice(0, 2).toUpperCase() || '--';
}

function nurseStat(label, value, icon, tone = '') {
  return `<article class="card-soft doctor-stat ${tone}"><span><i class="bi ${icon}"></i></span><div><small>${label}</small><strong>${value}</strong></div></article>`;
}

function nursePatients() {
  const term = document.getElementById('nursePatientSearch')?.value.toLowerCase() || '';
  const risk = document.getElementById('nurseRiskFilter')?.value || '';
  return (nurseData.patients || []).filter(p => {
    const hay = `${p.full_name} ${p.patient_code} ${p.risk_level} ${p.heart_rate || ''} ${p.spo2 || ''}`.toLowerCase();
    return (!term || hay.includes(term)) && (!risk || p.risk_level === risk);
  });
}

function renderNurseSummary(data) {
  const c = data.counts || {};
  const warnings = data.battery_warnings || [];
  const openAlerts = (data.alerts || []).filter(a => a.status === 'open').length;
  const deviceOffline = (data.patients || []).filter(p => !p.last_seen).length;
  document.getElementById('nurseSummary').innerHTML = [
    nurseStat('Assigned Patients', c.patients || 0, 'bi-people', 'tone-blue'),
    nurseStat('Open Alerts', openAlerts, 'bi-bell', 'tone-red'),
    nurseStat('Yellow / Red Risk', (c.yellow || 0) + (c.red || 0), 'bi-shield-exclamation', 'tone-yellow'),
    nurseStat('Battery Warnings', warnings.length, 'bi-battery-half', 'tone-yellow'),
    nurseStat('Connection Unknown', deviceOffline, 'bi-wifi-off', 'tone-red'),
    nurseStat('Telemedicine', (data.telemedicine || []).length, 'bi-camera-video', 'tone-green')
  ].join('');
}

function renderTriage(alerts) {
  const rows = (alerts || []).filter(a => a.status !== 'resolved');
  document.getElementById('nurseTriageQueue').innerHTML = rows.length ? rows.slice(0, 10).map(a => {
    const canResolve = ['battery', 'connection', 'system'].includes(a.alert_type);
    return `<div class="doctor-alert-row ${riskClass(a.severity)}">
      <span class="status-pill ${riskClass(a.severity)}">${esc(a.severity)}</span>
      <div><strong>${esc(a.patient_name || '--')}</strong><small>${esc(a.alert_type)} - ${esc(a.status)} - ${fmtTime(a.created_at)}</small><p>${esc(a.message || '')}</p></div>
      <a class="btn btn-sm ${canResolve ? 'btn-outline-success' : 'btn-outline-warning'}" href="alerts.php">${canResolve ? 'Resolve' : 'Escalate'}</a>
    </div>`;
  }).join('') : '<div class="empty-state"><i class="bi bi-check-circle"></i><strong>No triage alerts</strong><span>All assigned patients are currently stable.</span></div>';
}

function renderWarnings(data) {
  const battery = data.battery_warnings || [];
  const offline = (data.patients || []).filter(p => !p.last_seen);
  const rows = [
    ...battery.map(p => ({ icon: 'bi-battery-half', title: p.full_name, text: `Battery ${p.battery_level ?? '--'}%`, tone: 'yellow' })),
    ...offline.map(p => ({ icon: 'bi-wifi-off', title: p.full_name, text: 'No recent device sync', tone: 'red' }))
  ];
  document.getElementById('nurseDeviceWarnings').innerHTML = rows.length ? rows.map(row => `<div class="nurse-warning-row ${row.tone}">
    <i class="bi ${row.icon}"></i><div><strong>${esc(row.title)}</strong><small>${esc(row.text)}</small></div><a class="btn btn-sm btn-outline-primary" href="devices.php">Check</a>
  </div>`).join('') : '<div class="empty-state"><i class="bi bi-smartwatch"></i><strong>No device warnings</strong><span>Battery and connection status look good.</span></div>';
}

function renderLiveGrid() {
  const rows = nursePatients();
  if (!nurseSelectedPatientId && rows[0]) nurseSelectedPatientId = Number(rows[0].id);
  document.getElementById('nurseLiveGrid').innerHTML = rows.length ? rows.map(p => `<button class="nurse-live-card ${Number(p.id) === nurseSelectedPatientId ? 'active' : ''}" data-id="${p.id}" type="button">
    <div class="nurse-live-head"><span class="avatar-sm">${nurseInitials(p.full_name)}</span><div><strong>${esc(p.full_name)}</strong><small>${esc(p.patient_code)}</small></div><span class="status-pill ${riskClass(p.risk_level)}">${esc(p.risk_level)}</span></div>
    <div class="nurse-live-vitals">
      <div><span>HR</span><strong>${p.heart_rate ?? '--'}</strong></div>
      <div><span>SpO2</span><strong>${p.spo2 ?? '--'}%</strong></div>
      <div><span>Temp</span><strong>${p.temperature ?? '--'}</strong></div>
      <div><span>Battery</span><strong>${p.battery_level ?? '--'}%</strong></div>
    </div>
    <small class="muted">Last sync ${fmtTime(p.last_seen || p.recorded_at)}</small>
  </button>`).join('') : '<div class="empty-state"><i class="bi bi-search"></i><strong>No patients found</strong><span>Try another filter.</span></div>';
  document.querySelectorAll('.nurse-live-card').forEach(btn => btn.addEventListener('click', () => {
    nurseSelectedPatientId = Number(btn.dataset.id);
    renderLiveGrid();
    renderRiskPatients();
    renderSelectedNursePatient();
  }));
}

function selectedNursePatient() {
  return (nurseData.patients || []).find(p => Number(p.id) === nurseSelectedPatientId) || (nurseData.patients || [])[0] || {};
}

function renderRiskPatients() {
  const risky = (nurseData.patients || []).filter(p => p.risk_level !== 'green' || (nurseData.alerts || []).some(a => Number(a.patient_id) === Number(p.id) && a.status !== 'resolved'));
  document.getElementById('nurseRiskPatients').innerHTML = risky.length ? risky.map(p => `<button class="doctor-patient-row ${Number(p.id) === nurseSelectedPatientId ? 'active' : ''}" data-id="${p.id}" type="button">
    <span class="avatar-sm">${nurseInitials(p.full_name)}</span>
    <div><strong>${esc(p.full_name)}</strong><small>${esc(p.patient_code)} - HR ${p.heart_rate ?? '--'} - SpO2 ${p.spo2 ?? '--'}%</small></div>
    <span class="status-pill ${riskClass(p.risk_level)}">${esc(p.risk_level)}</span>
  </button>`).join('') : '<div class="empty-state"><i class="bi bi-shield-check"></i><strong>No risk patients</strong><span>No yellow/red risk patient in your queue.</span></div>';
  document.querySelectorAll('#nurseRiskPatients .doctor-patient-row').forEach(btn => btn.addEventListener('click', () => {
    nurseSelectedPatientId = Number(btn.dataset.id);
    renderRiskPatients();
    renderLiveGrid();
    renderSelectedNursePatient();
  }));
}

function renderSelectedNursePatient() {
  const p = selectedNursePatient();
  nurseSelectedPatientId = p.id ? Number(p.id) : null;
  document.getElementById('nurseSelectedProfile').href = p.id ? `patient-detail.php?patient_id=${p.id}` : 'patients.php';
  document.getElementById('nurseSelectedPatient').innerHTML = p.id ? `<div class="doctor-selected-head">
    <span class="avatar-xl">${nurseInitials(p.full_name)}</span>
    <div><h3>${esc(p.full_name)}</h3><p>${esc(p.patient_code)} - ${esc(p.gender || '--')}, ${p.age || '--'} years</p><span class="status-pill ${riskClass(p.risk_level)}">${esc(p.risk_level)}</span></div>
  </div>
  <div class="doctor-vital-mini">
    <div><span>Heart Rate</span><strong>${p.heart_rate ?? '--'} bpm</strong></div>
    <div><span>SpO2</span><strong>${p.spo2 ?? '--'}%</strong></div>
    <div><span>Temp</span><strong>${p.temperature ?? '--'}&deg;C</strong></div>
    <div><span>Fall</span><strong>${p.fall_detected == 1 ? 'Detected' : 'Normal'}</strong></div>
    <div><span>Battery</span><strong>${p.battery_level ?? '--'}%</strong></div>
    <div><span>Last Sync</span><strong>${fmtTime(p.last_seen || p.recorded_at)}</strong></div>
  </div>
  <div class="doctor-care-line"><span><i class="bi bi-person-vcard"></i> Doctor: ${esc(p.doctor_name || '--')}</span><span><i class="bi bi-person-heart"></i> Caregiver: ${esc(p.caregiver_name || '--')}</span></div>` : '<div class="empty-state"><i class="bi bi-person"></i><strong>No patient selected</strong></div>';
  renderNurseActions(p);
}

function renderNurseActions(p) {
  const patientAlerts = (nurseData.alerts || []).filter(a => Number(a.patient_id) === Number(p.id) && a.status !== 'resolved');
  document.getElementById('nurseMonitoringNotes').innerHTML = p.id ? `<div class="doctor-note-prompt">
    <i class="bi bi-journal-medical"></i>
    <div><strong>${esc(p.full_name)}</strong><span>Add monitoring note after call, medication reminder, or device check.</span></div>
    <a class="btn btn-sm btn-primary" href="patient-notes.php?patient_id=${p.id}">Add Note</a>
  </div>` : '<p class="muted">Select a patient first.</p>';
  document.getElementById('nurseEscalationActions').innerHTML = p.id ? `<div class="doctor-action-list">
    <a class="btn btn-outline-warning" href="alerts.php?patient_id=${p.id}"><i class="bi bi-arrow-up-circle"></i> Escalate ${patientAlerts.length} active alerts</a>
    <a class="btn btn-outline-primary" href="devices.php"><i class="bi bi-smartwatch"></i> Check device status</a>
    <a class="btn btn-outline-success" href="telemedicine.php?patient_id=${p.id}"><i class="bi bi-camera-video"></i> Coordinate session</a>
  </div>` : '<p class="muted">Select a patient first.</p>';
}

function renderNurseTelemedicine(rows) {
  document.getElementById('nurseTelemedicine').innerHTML = rows?.length ? rows.slice(0, 6).map(s => `<div class="doctor-session-row">
    <span class="status-pill connected">${esc(s.session_status)}</span>
    <div><strong>${esc(s.session_title)}</strong><small>${esc(s.patient_name)} - ${fmtTime(s.scheduled_at)}</small></div>
    <a class="btn btn-sm btn-outline-primary" href="${esc(s.session_url || `telemedicine-room.php?session_id=${s.id}`)}">Open</a>
  </div>`).join('') : '<div class="empty-state"><i class="bi bi-camera-video"></i><strong>No sessions</strong><span>No telemedicine sessions to coordinate.</span></div>';
}

async function loadNurseDashboard() {
  const res = await apiGet(window.SyncCareDashboardApi);
  if (!res.success) {
    if (res.message === 'Authentication required') location.href = 'login.php';
    else document.querySelector('.content-wrap').innerHTML = '<div class="card-soft"><h2>Permission denied</h2></div>';
    return;
  }
  nurseData = res.data || {};
  if (!nurseSelectedPatientId && nurseData.primary_patient?.id) nurseSelectedPatientId = Number(nurseData.primary_patient.id);
  renderNurseSummary(nurseData);
  renderTriage(nurseData.alerts || []);
  renderWarnings(nurseData);
  renderLiveGrid();
  renderRiskPatients();
  renderSelectedNursePatient();
  renderNurseTelemedicine(nurseData.telemedicine || []);
}

document.addEventListener('DOMContentLoaded', () => {
  document.getElementById('nursePatientSearch')?.addEventListener('input', () => { renderLiveGrid(); });
  document.getElementById('nurseRiskFilter')?.addEventListener('change', () => { renderLiveGrid(); });
  loadNurseDashboard();
  setInterval(loadNurseDashboard, 5000);
});
