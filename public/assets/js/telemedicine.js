async function loadTelemedicineSessions() {
  const res = await apiGet('api/telemedicine_sessions.php');
  const el = document.getElementById('telemedicineSessions');
  if (!res.success) {
    el.innerHTML = `<p class="muted">${esc(res.message || 'Cannot load sessions')}</p>`;
    return;
  }

  el.innerHTML = (res.sessions || []).map(session => {
    const room = session.session_url || `telemedicine-room.php?session_id=${session.id}`;
    return `<div class="session-item tele-session-row">
      <div>
        <span class="status-pill ${session.session_status === 'active' ? 'connected' : 'yellow'}">${esc(session.session_status)}</span>
        <strong>${esc(session.session_title || 'Remote consultation')}</strong>
        <small>${esc(session.patient_name || '')} with ${esc(session.doctor_name || '')}</small>
        <small>${fmtTime(session.scheduled_at)}</small>
      </div>
      <div class="tele-session-actions">
        <a class="btn btn-primary btn-sm" href="${esc(room)}"><i class="bi bi-camera-video"></i> Open Room</a>
        ${['doctor','admin'].includes(window.SyncCareUser?.role) ? `<button class="btn btn-outline-primary btn-sm" data-start-session="${session.id}"><i class="bi bi-play-fill"></i> Start</button>` : ''}
      </div>
    </div>`;
  }).join('') || '<p class="muted">No telemedicine sessions available.</p>';

  document.querySelectorAll('[data-start-session]').forEach(btn => {
    btn.addEventListener('click', async () => {
      const started = await apiPost('api/telemedicine_sessions.php', { action: 'start', session_id: Number(btn.dataset.startSession) });
      showToast(started.message || (started.success ? 'Session started' : 'Cannot start session'), started.success ? 'success' : 'danger');
      loadTelemedicineSessions();
    });
  });
}

async function createTelemedicineSession(event) {
  event.preventDefault();
  const form = event.currentTarget;
  const submit = form.querySelector('button[type="submit"]');
  const data = Object.fromEntries(new FormData(form).entries());
  data.action = 'create';
  data.patient_id = Number(data.patient_id || 0);
  if (data.doctor_id) data.doctor_id = Number(data.doctor_id);
  if (data.scheduled_at) data.scheduled_at = data.scheduled_at.replace('T', ' ') + ':00';

  submit.disabled = true;
  const res = await apiPost('api/telemedicine_sessions.php', data);
  submit.disabled = false;
  showToast(res.message || (res.success ? 'Session created' : 'Cannot create session'), res.success ? 'success' : 'danger');
  if (res.success) {
    form.reset();
    loadTelemedicineSessions();
  }
}

async function loadTelemedicineCreateOptions() {
  const patientSelect = document.getElementById('telePatientSelect');
  if (patientSelect) {
    const patients = await apiGet('api/patients.php');
    if (patients.success) {
      patientSelect.innerHTML = '<option value="">Select patient</option>' + (patients.patients || []).map(patient =>
        `<option value="${patient.id}">${esc(patient.full_name)} (${esc(patient.patient_code || '')})</option>`
      ).join('');
    }
  }

  const doctorSelect = document.getElementById('teleDoctorSelect');
  if (doctorSelect) {
    const doctors = await apiGet('api/admin/doctors.php');
    if (doctors.success) {
      doctorSelect.innerHTML = '<option value="">Select doctor</option>' + (doctors.doctors || []).map(doctor =>
        `<option value="${doctor.user_id}">${esc(doctor.full_name)} (${esc(doctor.staff_code || '')})</option>`
      ).join('');
    }
  }
}

document.addEventListener('DOMContentLoaded', () => {
  document.getElementById('refreshSessionsBtn')?.addEventListener('click', loadTelemedicineSessions);
  document.getElementById('createTelemedicineForm')?.addEventListener('submit', createTelemedicineSession);
  loadTelemedicineCreateOptions();
  loadTelemedicineSessions();
});
