<?php $requiredRoles=['doctor','nurse']; $pageTitle='Patient Notes'; $activePage='notes'; $pageScripts=['public/assets/js/patient-notes.js']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>
<section class="app-page-hero notes-hero"><div><span class="eyebrow">Care Notes</span><h2>Patient Notes</h2><p>Create monitoring or clinical notes according to your role permissions.</p></div></section>
<section class="settings-grid">
  <article class="card-soft elevated-form"><h3>Create Note</h3><form id="noteForm"><label class="form-label">Patient</label><select id="notePatient" name="patient_id" class="form-select"></select><label class="form-label mt-3">Note</label><textarea class="form-control" name="note_text" rows="6" required></textarea><button class="btn btn-primary mt-3">Save Note</button></form></article>
  <article class="card-soft"><div class="section-title"><span>Recent Notes</span><span class="muted">Scoped</span></div><div id="notesList" class="scroll-panel"></div></article>
</section>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
