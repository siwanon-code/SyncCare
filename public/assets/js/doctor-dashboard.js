let doctorData = {};
let doctorCharts = {};
let selectedPatientId = null;

function doctorInitials(name) {
  return String(name || '').split(' ').filter(Boolean).map(x => x[0]).join('').slice(0, 2).toUpperCase() || '--';
}

function doctorActivityValue(value) {
  return { none: 0, low: 1, medium: 2, high: 3 }[value] || 0;
}

function doctorStat(label, value, icon, tone = '') {
  return `<article class="card-soft doctor-stat ${tone}"><span><i class="bi ${icon}"></i></span><div><small>${label}</small><strong>${value}</strong></div></article>`;
}

function doctorChart(id, key, rows, color, type = 'line') {
  const el = document.getElementById(id);
  if (!el) return;
  if (doctorCharts[id]) doctorCharts[id].destroy();
  const labels = rows.map(row => new Date(row.recorded_at.replace(' ', 'T')).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }));
  const values = rows.map(row => key === 'motion_level' ? doctorActivityValue(row.motion_level) : Number(row[key] || 0));
  doctorCharts[id] = new Chart(el, {
    type,
    data: { labels, datasets: [{ data: values, borderColor: color, backgroundColor: color + '26', borderWidth: 2, pointRadius: 2, tension: .35, fill: type === 'line' }] },
    options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { x: { grid: { display: false } }, y: { beginAtZero: key === 'motion_level' } } }
  });
}

function renderRiskChart(counts) {
  const el = document.getElementById('doctorRiskChart');
  if (!el) return;
  if (doctorCharts.risk) doctorCharts.risk.destroy();
  doctorCharts.risk = new Chart(el, {
    type: 'doughnut',
    data: { labels: ['Green', 'Yellow', 'Red'], datasets: [{ data: [counts.green || 0, counts.yellow || 0, counts.red || 0], backgroundColor: ['#16a34a', '#f59e0b', '#ef4444'], borderWidth: 0 }] },
    options: { responsive: true, maintainAspectRatio: false, cutout: '68%', plugins: { legend: { position: 'bottom' } } }
  });
}

function renderDoctorSummary(data) {
  const c = data.counts || {};
  const medicalAlerts = data.medical_alerts || [];
  const critical = medicalAlerts.filter(a => a.severity === 'red' && a.status !== 'resolved').length;
  document.getElementById('doctorSummary').innerHTML = [
    doctorStat('My Patients', c.patients || 0, 'bi-people', 'tone-blue'),
    doctorStat('Medical Alerts', medicalAlerts.length, 'bi-exclamation-triangle', 'tone-red'),
    doctorStat('High Risk', c.red || 0, 'bi-shield-exclamation', 'tone-red'),
    doctorStat('Moderate Risk', c.yellow || 0, 'bi-exclamation-circle', 'tone-yellow'),
    doctorStat('Critical Open', critical, 'bi-activity', 'tone-red'),
    doctorStat('Telemedicine', (data.telemedicine || []).length, 'bi-camera-video', 'tone-green')
  ].join('');

  document.getElementById('riskBreakdown').innerHTML = `
    <div><span class="status-pill green">Green</span><strong>${c.green || 0}</strong></div>
    <div><span class="status-pill yellow">Yellow</span><strong>${c.yellow || 0}</strong></div>
    <div><span class="status-pill red">Red</span><strong>${c.red || 0}</strong></div>`;
  renderRiskChart(c);
}

function renderMedicalAlerts(alerts) {
  const rows = (alerts || []).filter(a => ['heart_rate', 'spo2', 'temperature', 'fall'].includes(a.alert_type));
  document.getElementById('medicalAlertQueue').innerHTML = rows.length ? rows.slice(0, 8).map(a => `<div class="doctor-alert-row ${riskClass(a.severity)}">
    <span class="status-pill ${riskClass(a.severity)}">${esc(a.severity)}</span>
    <div><strong>${esc(a.patient_name || '--')}</strong><small>${esc(a.alert_type)} - ${esc(a.status)} - ${fmtTime(a.created_at)}</small><p>${esc(a.message || '')}</p></div>
    <a class="btn btn-sm btn-outline-primary" href="alerts.php">Review</a>
  </div>`).join('') : '<div class="empty-state"><i class="bi bi-check-circle"></i><strong>No medical alerts</strong><span>Your assigned patients have no active medical alert queue.</span></div>';
}

function filteredPatients() {
  const term = document.getElementById('doctorPatientSearch')?.value.toLowerCase() || '';
  const risk = document.getElementById('doctorRiskFilter')?.value || '';
  return (doctorData.patients || []).filter(p => {
    const hay = `${p.full_name} ${p.patient_code} ${p.risk_level}`.toLowerCase();
    return (!term || hay.includes(term)) && (!risk || p.risk_level === risk);
  });
}

function renderPatientList() {
  const rows = filteredPatients();
  if (!selectedPatientId && rows[0]) selectedPatientId = Number(rows[0].id);
  document.getElementById('doctorPatientList').innerHTML = rows.length ? rows.map(p => `<button class="doctor-patient-row ${Number(p.id) === selectedPatientId ? 'active' : ''}" data-id="${p.id}" type="button">
    <span class="avatar-sm">${doctorInitials(p.full_name)}</span>
    <div><strong>${esc(p.full_name)}</strong><small>${esc(p.patient_code)} - HR ${p.heart_rate ?? '--'} - SpO2 ${p.spo2 ?? '--'}% - ${fmtTime(p.recorded_at)}</small></div>
    <span class="status-pill ${riskClass(p.risk_level)}">${esc(p.risk_level)}</span>
  </button>`).join('') : '<div class="empty-state"><i class="bi bi-search"></i><strong>No patients found</strong><span>Try another search or risk filter.</span></div>';
  document.querySelectorAll('.doctor-patient-row').forEach(btn => btn.addEventListener('click', () => {
    selectedPatientId = Number(btn.dataset.id);
    renderPatientList();
    renderSelectedPatient();
  }));
}

function selectedPatient() {
  return (doctorData.patients || []).find(p => Number(p.id) === selectedPatientId) || (doctorData.patients || [])[0] || {};
}

function renderSelectedPatient() {
  const p = selectedPatient();
  selectedPatientId = p.id ? Number(p.id) : null;
  document.getElementById('doctorSelectedProfile').href = p.id ? `patient-detail.php?patient_id=${p.id}` : 'patients.php';
  document.getElementById('doctorSelectedPatient').innerHTML = p.id ? `<div class="doctor-selected-head">
    <span class="avatar-xl">${doctorInitials(p.full_name)}</span>
    <div><h3>${esc(p.full_name)}</h3><p>${esc(p.patient_code)} - ${esc(p.gender || '--')}, ${p.age || '--'} years</p><span class="status-pill ${riskClass(p.risk_level)}">${esc(p.risk_level)}</span></div>
  </div>
  <div class="doctor-vital-mini">
    <div><span>Heart Rate</span><strong>${p.heart_rate ?? '--'} bpm</strong></div>
    <div><span>SpO2</span><strong>${p.spo2 ?? '--'}%</strong></div>
    <div><span>Temp</span><strong>${p.temperature ?? '--'}&deg;C</strong></div>
    <div><span>Device</span><strong>${esc(p.device_name || 'No device')}</strong></div>
    <div><span>Battery</span><strong>${p.battery_level ?? '--'}%</strong></div>
    <div><span>Last Sync</span><strong>${fmtTime(p.last_seen || p.recorded_at)}</strong></div>
  </div>
  <div class="doctor-care-line"><span><i class="bi bi-person-heart"></i> Nurse: ${esc(p.nurse_name || '--')}</span><span><i class="bi bi-people"></i> Caregiver: ${esc(p.caregiver_name || '--')}</span></div>` : '<div class="empty-state"><i class="bi bi-person"></i><strong>No patient selected</strong></div>';

  const vital = p || {};
  document.getElementById('doctorHeartNow').textContent = `${vital.heart_rate ?? '--'} bpm`;
  document.getElementById('doctorSpo2Now').textContent = `${vital.spo2 ?? '--'}%`;
  document.getElementById('doctorTempNow').innerHTML = `${vital.temperature ?? '--'}&deg;C`;
  document.getElementById('doctorMotionNow').textContent = vital.motion_level || '--';
  const trend = (doctorData.trend && doctorData.trend.length) ? doctorData.trend : (doctorData.recent_log || []).slice().reverse();
  doctorChart('doctorHeartChart', 'heart_rate', trend, '#ef4444');
  doctorChart('doctorSpo2Chart', 'spo2', trend, '#0d6efd');
  doctorChart('doctorTempChart', 'temperature', trend, '#f59e0b');
  doctorChart('doctorActivityChart', 'motion_level', trend, '#16a34a', 'bar');
  renderDoctorActions(p);
}

function renderDoctorActions(p) {
  const alerts = (doctorData.medical_alerts || []).filter(a => !p.id || Number(a.patient_id) === Number(p.id));
  document.getElementById('doctorClinicalNotes').innerHTML = p.id ? `<div class="doctor-note-prompt">
    <i class="bi bi-journal-medical"></i>
    <div><strong>${esc(p.full_name)}</strong><span>Open clinical notes to add diagnosis, follow-up observation, or care plan.</span></div>
    <a class="btn btn-sm btn-primary" href="patient-notes.php?patient_id=${p.id}">Add Clinical Note</a>
  </div>` : '<p class="muted">Select a patient first.</p>';
  document.getElementById('doctorRiskActions').innerHTML = p.id ? `<div class="doctor-action-list">
    <a class="btn btn-outline-danger" href="alerts.php?patient_id=${p.id}"><i class="bi bi-exclamation-triangle"></i> Review ${alerts.length} medical alerts</a>
    <a class="btn btn-outline-primary" href="reports.php?patient_id=${p.id}"><i class="bi bi-clipboard-data"></i> Open trend report</a>
    <a class="btn btn-outline-success" href="telemedicine.php?patient_id=${p.id}"><i class="bi bi-camera-video"></i> Start consultation</a>
  </div>` : '<p class="muted">Select a patient first.</p>';
}

function renderTelemedicine(rows) {
  document.getElementById('doctorTelemedicine').innerHTML = rows?.length ? rows.slice(0, 6).map(s => `<div class="doctor-session-row">
    <span class="status-pill connected">${esc(s.session_status)}</span>
    <div><strong>${esc(s.session_title)}</strong><small>${esc(s.patient_name)} - ${fmtTime(s.scheduled_at)}</small></div>
    <a class="btn btn-sm btn-outline-primary" href="${esc(s.session_url || `telemedicine-room.php?session_id=${s.id}`)}">Open</a>
  </div>`).join('') : '<div class="empty-state"><i class="bi bi-camera-video"></i><strong>No sessions</strong><span>No telemedicine sessions in your queue.</span></div>';
}

async function loadDoctorDashboard() {
  const res = await apiGet(window.SyncCareDashboardApi);
  if (!res.success) {
    if (res.message === 'Authentication required') location.href = 'login.php';
    else document.querySelector('.content-wrap').innerHTML = '<div class="card-soft"><h2>Permission denied</h2></div>';
    return;
  }
  doctorData = res.data || {};
  if (!selectedPatientId && doctorData.primary_patient?.id) selectedPatientId = Number(doctorData.primary_patient.id);
  renderDoctorSummary(doctorData);
  renderMedicalAlerts(doctorData.medical_alerts || []);
  renderPatientList();
  renderSelectedPatient();
  renderTelemedicine(doctorData.telemedicine || []);
}

document.addEventListener('DOMContentLoaded', () => {
  document.getElementById('doctorPatientSearch')?.addEventListener('input', renderPatientList);
  document.getElementById('doctorRiskFilter')?.addEventListener('change', renderPatientList);
  loadDoctorDashboard();
  setInterval(loadDoctorDashboard, 5000);
});
