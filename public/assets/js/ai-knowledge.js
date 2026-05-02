async function loadAiDocuments() {
  const res = await apiGet('api/admin/ai_documents.php');
  const body = document.getElementById('aiDocumentsBody');
  body.innerHTML = (res.documents || []).length ? res.documents.map(doc => `<tr>
    <td>${esc(doc.title)}</td>
    <td>${esc(doc.original_filename)}</td>
    <td><span class="status-pill ${doc.status === 'indexed' ? 'connected' : 'red'}">${esc(doc.status)}</span></td>
    <td>${doc.chunks || 0}</td>
    <td>${esc(doc.uploaded_by_name || 'System')}</td>
    <td>${fmtTime(doc.created_at)}</td>
  </tr>`).join('') : '<tr><td colspan="6">No indexed documents.</td></tr>';
}

async function loadAiSettings() {
  const res = await apiGet('api/admin/ai_settings.php');
  const s = res.settings || {};
  document.getElementById('hfToken').value = s.AI_HF_API_TOKEN || '';
  document.getElementById('hfModel').value = s.AI_HF_MODEL || 'openai/gpt-oss-120b:fastest';
  document.getElementById('localThreshold').value = s.AI_LOCAL_THRESHOLD || '1';
}

async function uploadAiDocument(event) {
  event.preventDefault();
  const form = event.currentTarget;
  const button = form.querySelector('button[type="submit"]');
  button.disabled = true;
  try {
    const headers = window.SyncCareCsrfToken ? { 'X-CSRF-TOKEN': window.SyncCareCsrfToken } : {};
    const res = await fetch('api/admin/ai_documents.php', { method: 'POST', credentials: 'same-origin', headers, body: new FormData(form) });
    const data = await res.json();
    showToast(data.message || 'Upload complete', data.success ? 'success' : 'danger');
    if (data.success) {
      form.reset();
      loadAiDocuments();
    }
  } catch (error) {
    showToast('Cannot upload document', 'danger');
  }
  button.disabled = false;
}

async function saveAiSettings(event) {
  event.preventDefault();
  const data = Object.fromEntries(new FormData(event.currentTarget).entries());
  const res = await apiPost('api/admin/ai_settings.php', data);
  showToast(res.message || 'Saved', res.success ? 'success' : 'danger');
}

document.addEventListener('DOMContentLoaded', () => {
  document.getElementById('aiDocumentForm')?.addEventListener('submit', uploadAiDocument);
  document.getElementById('aiSettingsForm')?.addEventListener('submit', saveAiSettings);
  loadAiSettings();
  loadAiDocuments();
});
