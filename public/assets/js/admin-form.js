async function loadCareTeam() {
  const d = await apiGet('api/admin/doctors.php');
  const n = await apiGet('api/admin/nurses.php');
  const ds = document.getElementById('doctorSelect');
  const ns = document.getElementById('nurseSelect');
  if (ds) {
    ds.innerHTML = '<option value="">Doctor</option>' + (d.doctors || []).map(x => `<option value="${x.user_id}">${esc(x.full_name)} (${esc(x.staff_code)})</option>`).join('');
  }
  if (ns) {
    ns.innerHTML = '<option value="">Nurse</option>' + (n.nurses || []).map(x => `<option value="${x.user_id}">${esc(x.full_name)} (${esc(x.staff_code)})</option>`).join('');
  }
}

function msg(text, type) {
  document.getElementById('formMessage').innerHTML = `<div class="alert alert-${type}">${esc(text)}</div>`;
}

function setFormValues(form, data) {
  Object.entries(data || {}).forEach(([key, value]) => {
    const field = form.elements[key];
    if (!field || value === null || value === undefined) return;
    field.value = value;
  });
}

async function loadEditRecord(form) {
  const params = new URLSearchParams(window.location.search);
  const kind = form.dataset.kind;
  const id = params.get('id');
  const userId = params.get('user_id');
  const recordId = params.get('record_id');
  let url = '';

  if (kind === 'patients' && (id || recordId)) {
    url = `api/admin/patients.php?id=${encodeURIComponent(id || recordId)}`;
  }
  if ((kind === 'doctors' || kind === 'nurses') && userId) {
    url = `api/admin/${kind}.php?user_id=${encodeURIComponent(userId)}`;
  }
  if (!url) return;

  const res = await apiGet(url);
  if (!res.success) {
    msg(res.message || 'Unable to load record', 'danger');
    return;
  }

  const row = kind === 'patients' ? res.patient : res[kind.slice(0, -1)];
  setFormValues(form, row || {});
  if (kind === 'patients' && row?.id) {
    form.elements.id.value = row.id;
  }
  if ((kind === 'doctors' || kind === 'nurses') && row?.user_id) {
    form.elements.user_id.value = row.user_id;
  }
}

document.addEventListener('DOMContentLoaded', async () => {
  const form = document.querySelector('.admin-form');
  await loadCareTeam();
  if (form) {
    await loadEditRecord(form);
  }
  form?.addEventListener('submit', async e => {
    e.preventDefault();
    const btn = e.submitter;
    btn.disabled = true;
    const data = Object.fromEntries(new FormData(form).entries());
    Object.keys(data).forEach(k => {
      if (data[k] === '') delete data[k];
    });
    const res = await apiPost(`api/admin/${form.dataset.kind}.php`, data);
    msg(res.message || 'Saved', res.success ? 'success' : 'danger');
    btn.disabled = false;
    if (res.success && !data.id && !data.user_id) {
      form.reset();
    }
  });
});
