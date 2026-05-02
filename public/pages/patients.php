<?php $requiredRoles=['admin','doctor','nurse']; $pageTitle='Patients'; $activePage='patients'; $pageScripts=['public/assets/js/patients.js']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>
<section class="app-page-hero patients-hero">
  <div><span class="eyebrow">Care Team</span><h2>Patients</h2><p>Monitor assigned patients, risk status, latest vitals and connected watch devices.</p></div>
  <?php if (($currentUser['role'] ?? '') === 'admin'): ?><a class="btn btn-light" href="patient-form.php"><i class="bi bi-person-plus"></i> Add Patient</a><?php endif; ?>
</section>
<article class="card-soft filter-card"><div class="toolbar"><input id="patientSearch" class="form-control" placeholder="Search patient name or code"><select id="riskFilter" class="form-select"><option value="">All risk levels</option><option value="green">Green</option><option value="yellow">Yellow</option><option value="red">Red</option></select></div></article>
<div class="page-scroll-wrap"><div class="grid-list" id="patientsGrid"></div></div>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
