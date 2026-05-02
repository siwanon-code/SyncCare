(function () {
  const form = document.getElementById('graphragForm');
  const answer = document.getElementById('cdssAnswer');
  const notice = document.getElementById('cdssNotice');
  const evidence = document.getElementById('cdssEvidence');
  const confidence = document.getElementById('cdssConfidence');
  const modePill = document.getElementById('cdssMode');

  function renderEvidence(items) {
    if (!items || !items.length) {
      evidence.innerHTML = '<p class="muted">No evidence returned.</p>';
      return;
    }
    evidence.innerHTML = items.map((item) => `
      <div class="cdss-evidence-row">
        <div>
          <strong>${esc(item.path || item.type || 'Evidence')}</strong>
          <small>${esc(item.source || 'Neo4j')}</small>
        </div>
        <ul>${(item.facts || []).map((fact) => `<li>${esc(fact)}</li>`).join('')}</ul>
      </div>
    `).join('');
  }

  async function submitQuery(event) {
    event.preventDefault();
    const payload = {
      mode: document.getElementById('graphragMode').value,
      patient_code: document.getElementById('patientCode').value.trim(),
      question: document.getElementById('graphragQuestion').value.trim(),
    };
    answer.textContent = 'Querying...';
    evidence.innerHTML = '';
    const res = await apiPost('api/graphrag_query.php', payload);
    if (!res.success) {
      answer.textContent = res.message || 'GraphRAG request failed.';
      notice.textContent = 'Clinical decision support only.';
      confidence.textContent = '--';
      modePill.textContent = 'Error';
      modePill.className = 'status-pill red';
      return;
    }
    const result = res.result || {};
    answer.textContent = result.answer || 'No answer returned.';
    notice.textContent = result.clinical_safety_notice || 'Clinical decision support only.';
    confidence.textContent = `Confidence ${Math.round((result.confidence || 0) * 100)}%`;
    modePill.textContent = result.insufficient_evidence ? 'Insufficient evidence' : (result.mode || payload.mode);
    modePill.className = `status-pill ${result.insufficient_evidence ? 'red' : 'connected'}`;
    renderEvidence(result.evidence || []);
  }

  document.getElementById('sampleRule')?.addEventListener('click', () => {
    document.getElementById('patientCode').value = '';
    document.getElementById('graphragQuestion').value = 'What should the system recommend when SpO2 is below 90?';
  });
  document.getElementById('sampleSafety')?.addEventListener('click', () => {
    document.getElementById('patientCode').value = '';
    document.getElementById('graphragQuestion').value = 'What should the system do if there is insufficient graph evidence?';
  });
  form?.addEventListener('submit', submitQuery);
})();

