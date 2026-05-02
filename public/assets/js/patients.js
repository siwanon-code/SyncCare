let allPatients = [];

function card(p) {
  return `<article class="card-soft patient-mini">
    <div class="section-title">
      <span>${esc(p.full_name)}</span>
      <span class="status-pill ${riskClass(p.risk_level)}">${esc(p.risk_level)}</span>
    </div>
    <p class="muted">${esc(p.patient_code)} - ${esc(p.gender)}, ${p.age} Years</p>
    <div class="numbers">
      <span><i class="bi bi-heart-pulse me-1 text-danger"></i>${p.heart_rate ?? '--'} bpm</span>
      <span><i class="bi bi-droplet me-1 text-primary"></i>${p.spo2 ?? '--'}%</span>
      <span><i class="bi bi-thermometer-half me-1 text-warning"></i>${p.temperature ?? '--'} C</span>
    </div>
    <p><i class="bi bi-smartwatch me-1"></i>Device: ${esc(p.device_name || 'Unassigned')}</p>
    <a class="btn btn-outline-primary btn-sm" href="patient-detail.php?patient_id=${p.id}">View detail <i class="bi bi-chevron-right"></i></a>
    ${window.SyncCareUser?.role === 'admin' ? `<a class="btn btn-outline-secondary btn-sm" href="patient-form.php?id=${p.id}">Edit</a>` : ''}
  </article>`;
}

function renderPatients() {
  const q = (document.getElementById('patientSearch')?.value || '').toLowerCase();
  const risk = document.getElementById('riskFilter')?.value || '';
  const rows = allPatients.filter(p => (!q || p.full_name.toLowerCase().includes(q) || p.patient_code.toLowerCase().includes(q)) && (!risk || p.risk_level === risk));
  document.getElementById('patientsGrid').innerHTML = rows.length ? rows.map(card).join('') : '<div class="card-soft empty-state"><i class="bi bi-search"></i><strong>No patients found.</strong><span>Try a different search or risk filter.</span></div>';
}

async function loadPatients() {
  const url = window.SyncCareUser?.role === 'admin' ? 'api/admin/patients.php' : 'api/patients.php';
  const res = await apiGet(url);
  if (!res.success && window.SyncCareUser?.role === 'patient') {
    const d = await apiGet('api/dashboard.php');
    allPatients = d.patient ? [{ ...d.patient, ...(d.latest_vitals || {}), device_name: d.device?.device_name || 'SyncCare Watch' }] : [];
  } else {
    allPatients = res.patients || [];
  }
  renderPatients();
}

document.addEventListener('DOMContentLoaded', () => {
  loadPatients();
  setInterval(loadPatients, 5000);
  document.getElementById('patientSearch')?.addEventListener('input', renderPatients);
  document.getElementById('riskFilter')?.addEventListener('change', renderPatients);
});
