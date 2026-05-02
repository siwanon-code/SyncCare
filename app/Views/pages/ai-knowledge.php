<?php require __DIR__ . '/../layout/layout_top.php'; ?>
<section class="app-page-hero users-hero">
  <div><span class="eyebrow">Local AI</span><h2>AI Knowledge Base</h2><p>Upload PDF/TXT documents for SyncCare Chat to answer from local knowledge first, then Hugging Face fallback.</p></div>
</section>

<section class="settings-grid">
  <article class="card-soft elevated-form">
    <div class="section-title"><span>Upload Training Document</span><span class="muted">PDF/TXT</span></div>
    <form id="aiDocumentForm">
      <label class="form-label">Title</label>
      <input class="form-control" name="title" placeholder="Document title">
      <label class="form-label mt-3">Document</label>
      <input class="form-control" name="document" type="file" accept=".pdf,.txt,application/pdf,text/plain" required>
      <button class="btn btn-primary mt-3" type="submit"><i class="bi bi-cloud-upload"></i> Upload & Index</button>
    </form>
  </article>

  <article class="card-soft elevated-form">
    <div class="section-title"><span>Hugging Face Fallback</span><span class="muted">Optional</span></div>
    <form id="aiSettingsForm">
      <label class="form-label">HF API Token</label>
      <input class="form-control" name="AI_HF_API_TOKEN" id="hfToken" placeholder="hf_...">
      <label class="form-label mt-3">Model</label>
      <input class="form-control" name="AI_HF_MODEL" id="hfModel" placeholder="openai/gpt-oss-120b:fastest">
      <label class="form-label mt-3">Local Match Threshold</label>
      <input class="form-control" name="AI_LOCAL_THRESHOLD" id="localThreshold" type="number" min="1" max="10">
      <button class="btn btn-primary mt-3" type="submit"><i class="bi bi-check2-circle"></i> Save AI Settings</button>
    </form>
  </article>
</section>

<article class="card-soft mt-3 table-card">
  <div class="section-title"><span>Indexed Documents</span><span class="muted">Local RAG source</span></div>
  <div class="table-responsive">
    <table class="table align-middle">
      <thead><tr><th>Title</th><th>File</th><th>Status</th><th>Chunks</th><th>Uploaded By</th><th>Created</th></tr></thead>
      <tbody id="aiDocumentsBody"></tbody>
    </table>
  </div>
</article>
<?php require __DIR__ . '/../layout/layout_bottom.php'; ?>
