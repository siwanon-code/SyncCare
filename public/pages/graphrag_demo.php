<?php
$pageTitle = 'GraphRAG CDSS';
$activePage = 'cdss';
$requiredRoles = ['admin', 'doctor', 'nurse'];
$pageScripts = ['public/assets/js/graphrag-demo.js?v=20260501-cdss'];
require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php';
?>
<section class="app-page-hero cdss-hero">
  <div>
    <span class="eyebrow">Clinical AI</span>
    <h2>GraphRAG CDSS</h2>
    <p>Evidence-grounded clinical decision support for remote monitoring review.</p>
  </div>
  <span class="hero-live-pill"><i></i> Safety mode</span>
</section>

<section class="cdss-workbench">
  <form class="card-soft cdss-query-panel" id="graphragForm">
    <div class="section-title"><span>Ask CDSS</span><span class="status-pill connected">Graph evidence</span></div>
    <label class="form-label" for="graphragMode">Mode</label>
    <select class="form-select" id="graphragMode" name="mode">
      <option value="graphrag">GraphRAG/CDSS Mode</option>
      <option value="vanilla">Vanilla RAG Baseline</option>
    </select>
    <label class="form-label mt-3" for="patientCode">Patient code</label>
    <input class="form-control" id="patientCode" name="patient_code" value="PT-2026-00125">
    <label class="form-label mt-3" for="graphragQuestion">Question</label>
    <textarea class="form-control" id="graphragQuestion" name="question" rows="5" required>Why is patient PT-2026-00125 high risk?</textarea>
    <div class="cdss-actions">
      <button class="btn btn-primary" type="submit"><i class="bi bi-send"></i> Query</button>
      <button class="btn btn-outline-secondary" type="button" id="sampleRule"><i class="bi bi-clipboard-pulse"></i> Rule</button>
      <button class="btn btn-outline-secondary" type="button" id="sampleSafety"><i class="bi bi-shield-exclamation"></i> Safety</button>
    </div>
  </form>

  <article class="card-soft cdss-answer-panel">
    <div class="section-title"><span>Answer</span><strong id="cdssConfidence">--</strong></div>
    <div class="cdss-notice" id="cdssNotice">Clinical decision support only.</div>
    <div class="cdss-answer" id="cdssAnswer">Awaiting query.</div>
    <div class="section-title mt-4"><span>Evidence</span><span id="cdssMode" class="status-pill yellow">Pending</span></div>
    <div class="cdss-evidence-list" id="cdssEvidence"></div>
  </article>
</section>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>

