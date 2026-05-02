let patientCharts = {};

function patientInitials(name) {
  return String(name || '').split(' ').filter(Boolean).map(part => part[0]).join('').slice(0, 2).toUpperCase() || '--';
}

function patientActivityValue(value) {
  return { none: 0, low: 1, medium: 2, high: 3 }[value] || 0;
}

function patientChart(id, key, rows, color, type = 'line') {
  const el = document.getElementById(id);
  if (!el) return;
  if (patientCharts[id]) patientCharts[id].destroy();

  const labels = rows.map(row => new Date(row.recorded_at.replace(' ', 'T')).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' }));
  const values = rows.map(row => key === 'motion_level' ? patientActivityValue(row.motion_level) : Number(row[key] || 0));

  patientCharts[id] = new Chart(el, {
    type,
    data: {
      labels,
      datasets: [{
        data: values,
        borderColor: color,
        backgroundColor: color + '26',
        borderWidth: 2,
        pointRadius: 2,
        tension: 0.35,
        fill: type === 'line'
      }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { display: false } },
      scales: {
        x: { grid: { display: false } },
        y: { beginAtZero: key === 'motion_level', ticks: key === 'motion_level' ? { callback: value => ['None', 'Low', 'Med', 'High'][value] || '' } : {} }
      }
    }
  });
}

function renderPatientVitalCards(vital, patient) {
  const cards = [
    ['heart', 'bi-heart-pulse', 'Heart Rate', `${vital?.heart_rate ?? '--'} bpm`, 'Normal'],
    ['spo2', 'bi-droplet', 'SpO2', `${vital?.spo2 ?? '--'}%`, 'Normal'],
    ['temp', 'bi-thermometer-half', 'Temperature', `${vital?.temperature ?? '--'}&deg;C`, 'Normal'],
    ['fall', 'bi-person-walking', 'Fall Detection', vital?.fall_detected == 1 ? 'Detected' : 'Normal', vital?.fall_detected == 1 ? 'Needs attention' : 'No falls detected'],
    ['battery', 'bi-battery-charging', 'Battery', `${patient?.battery_level ?? vital?.battery_level ?? '--'}%`, 'Good'],
    ['wifi', 'bi-wifi', 'Connectivity', patient?.last_seen ? 'Connected' : 'Unknown', 'Wi-Fi']
  ];

  document.getElementById('patientVitalCards').innerHTML = cards.map(card => `<article class="card-soft patient-vital-card vital-${card[0]}">
    <span class="vital-icon"><i class="bi ${card[1]}"></i></span>
    <div class="vital-content">
      <span class="vital-label">${card[2]}</span>
      <strong class="vital-value">${card[3]}</strong>
      <span class="vital-status"><i></i>${card[4]}</span>
    </div>
  </article>`).join('');
}

function renderPatientAlerts(alerts) {
  const normalItems = [
    ['bi-check-circle-fill', 'No fall detected', 'System normal'],
    ['bi-heart-fill', 'Vitals stable', 'All parameters are within normal range.'],
    ['bi-battery-full', 'Battery above threshold', 'Battery level is healthy']
  ];
  const rows = alerts?.length ? alerts.slice(0, 5).map(alert => `<div class="patient-alert-row">
    <i class="bi bi-exclamation-triangle-fill alert-${riskClass(alert.severity)}"></i>
    <div><strong>${esc(alert.message)}</strong><small>${esc(alert.status)} - ${fmtTime(alert.created_at)}</small></div>
  </div>`) : normalItems.map(item => `<div class="patient-alert-row">
    <i class="bi ${item[0]}"></i>
    <div><strong>${item[1]}</strong><small>${item[2]}</small></div>
  </div>`);

  document.getElementById('patientAlerts').innerHTML = rows.join('');
}

function renderPatientTelemedicine(sessions, patient) {
  const session = sessions?.[0];
  const roomUrl = session?.session_url || (session?.id ? `telemedicine-room.php?session_id=${session.id}` : 'telemedicine.php');
  document.getElementById('patientTelemedicine').innerHTML = `<div class="telemedicine-mock">
    <div class="telemedicine-screen">
      <span class="status-pill connected"><i class="bi bi-circle-fill"></i> Online</span>
      <i class="bi bi-person-video3"></i>
    </div>
    <div class="telemedicine-footer">
      <div>
        <strong>${esc(session?.doctor_name || patient?.doctor_name || 'Care Team')}</strong>
        <small>${esc(session?.session_title || 'Remote Consultation')}</small>
      </div>
      <div class="call-actions">
        <a class="icon-btn" href="${esc(roomUrl)}" title="Open consultation"><i class="bi bi-camera-video"></i></a>
        <a class="icon-btn call-end" href="${esc(roomUrl)}" title="Join call"><i class="bi bi-telephone-fill"></i></a>
      </div>
    </div>
  </div>`;
}

function renderPatientLog(rows) {
  document.getElementById('patientRecentLog').innerHTML = rows?.length ? rows.slice(0, 5).map(row => `<tr>
    <td>${fmtTime(row.recorded_at)}</td>
    <td>${row.heart_rate ?? '--'}</td>
    <td>${row.spo2 ?? '--'}%</td>
    <td>${row.temperature ?? '--'}&deg;C</td>
    <td><span class="status-pill green">Normal</span></td>
  </tr>`).join('') : '<tr><td colspan="5">No recent data.</td></tr>';
}

async function loadPatientDashboard() {
  const res = await apiGet(window.SyncCareDashboardApi);
  if (!res.success) {
    if (res.message === 'Authentication required') location.href = 'login.php';
    else document.querySelector('.content-wrap').innerHTML = '<div class="card-soft"><h2>Permission denied</h2></div>';
    return;
  }

  const data = res.data || {};
  const patient = data.primary_patient || {};
  const vital = data.latest_vitals || patient || {};
  const trend = data.trend || [];

  document.getElementById('patientInitials').textContent = patientInitials(patient.full_name);
  document.getElementById('patientName').textContent = patient.full_name || 'No patient';
  document.getElementById('patientMeta').textContent = `${patient.gender || '--'}, ${patient.age || '--'} Years`;
  document.getElementById('patientCode').textContent = patient.patient_code || '--';
  document.getElementById('lastSync').textContent = fmtTime(patient.last_seen || patient.recorded_at);
  document.getElementById('doctorName').textContent = patient.doctor_name || '--';
  document.getElementById('nurseName').textContent = patient.nurse_name || '--';
  document.getElementById('caregiverName').textContent = patient.caregiver_name || '--';
  document.getElementById('profileLink').href = patient.id ? `patient-detail.php?patient_id=${patient.id}` : 'patient-detail.php';
  document.getElementById('deviceName').textContent = patient.device_name || 'SyncCare Watch';
  document.getElementById('deviceBattery').textContent = `${patient.battery_level ?? vital.battery_level ?? '--'}%`;

  const risk = patient.risk_level || 'green';
  document.getElementById('riskCard').className = `card-soft patient-risk-card risk-card risk-${risk}`;
  document.getElementById('riskLevel').textContent = risk.charAt(0).toUpperCase() + risk.slice(1);
  document.getElementById('riskText').textContent = { green: 'Low Risk', yellow: 'Moderate Risk', red: 'High Risk' }[risk] || '--';
  document.getElementById('riskDescription').textContent = risk === 'green' ? 'All vitals are within normal range.' : 'Please review recent alerts and vitals.';

  document.getElementById('heartNow').textContent = `${vital.heart_rate ?? '--'} bpm`;
  document.getElementById('spo2Now').textContent = `${vital.spo2 ?? '--'}%`;
  document.getElementById('tempNow').innerHTML = `${vital.temperature ?? '--'}&deg;C`;
  document.getElementById('motionNow').textContent = vital.motion_level || '--';

  renderPatientVitalCards(vital, patient);
  renderPatientAlerts(data.alerts || []);
  renderPatientTelemedicine(data.telemedicine || [], patient);
  renderPatientLog(data.recent_log || trend);
  patientChart('patientHeartChart', 'heart_rate', trend, '#16a34a');
  patientChart('patientSpo2Chart', 'spo2', trend, '#0d6efd');
  patientChart('patientTempChart', 'temperature', trend, '#8b5cf6');
  patientChart('patientActivityChart', 'motion_level', trend, '#f59e0b', 'bar');
}

document.addEventListener('DOMContentLoaded', () => {
  loadPatientDashboard();
  setInterval(loadPatientDashboard, 5000);
});
