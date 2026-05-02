function auditParams() {
  const scope = document.getElementById('auditScope')?.value || 'all';
  const params = new URLSearchParams({ scope });

  if (scope === 'date') {
    const date = document.getElementById('auditDate')?.value || '';
    if (!date) return null;
    params.set('date', date);
  }

  if (scope === 'month') {
    const month = document.getElementById('auditMonth')?.value || '';
    if (!month) return null;
    params.set('month', month);
  }

  if (scope === 'year') {
    const year = document.getElementById('auditYear')?.value || '';
    if (!/^\d{4}$/.test(year)) return null;
    params.set('year', year);
  }

  return params;
}

function syncAuditFilters() {
  const scope = document.getElementById('auditScope')?.value || 'all';
  document.querySelectorAll('.audit-filter').forEach(el => el.classList.add('d-none'));
  document.querySelector(`.audit-${scope}`)?.classList.remove('d-none');
}

async function loadAuditLogs() {
  const params = auditParams();
  if (!params) {
    showToast('กรุณาเลือกช่วงเวลาสำหรับ Audit Logs', 'warning');
    return;
  }

  const res = await apiGet(`api/audit_logs.php?${params.toString()}`);
  const body = document.getElementById('auditBody');

  if (!res.success) {
    body.innerHTML = `<tr><td colspan="6">${esc(res.message || 'Cannot load audit logs')}</td></tr>`;
    return;
  }

  body.innerHTML = (res.logs || []).map(l => `<tr>
    <td>${fmtTime(l.created_at)}</td>
    <td>${esc(l.full_name || 'System')}</td>
    <td>${esc(l.role || '')}</td>
    <td>${esc(l.action)}</td>
    <td>${esc(l.description)}</td>
    <td>${esc(l.ip_address || '')}</td>
  </tr>`).join('') || '<tr><td colspan="6">No logs.</td></tr>';
}

function exportAuditPdf(event) {
  event.preventDefault();
  const params = auditParams();
  if (!params) {
    showToast('กรุณาเลือกช่วงเวลาก่อน Export PDF', 'warning');
    return;
  }

  window.location.href = `api/audit_logs_export_pdf.php?${params.toString()}`;
}

document.addEventListener('DOMContentLoaded', () => {
  const today = new Date();
  const yyyy = today.getFullYear();
  const mm = String(today.getMonth() + 1).padStart(2, '0');
  const dd = String(today.getDate()).padStart(2, '0');

  document.getElementById('auditDate').value = `${yyyy}-${mm}-${dd}`;
  document.getElementById('auditMonth').value = `${yyyy}-${mm}`;
  document.getElementById('auditYear').value = yyyy;
  document.getElementById('auditScope').addEventListener('change', syncAuditFilters);
  document.getElementById('auditApplyFilter').addEventListener('click', loadAuditLogs);
  document.getElementById('auditExportForm').addEventListener('submit', exportAuditPdf);

  syncAuditFilters();
  loadAuditLogs();
});
