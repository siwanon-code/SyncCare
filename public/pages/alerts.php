<?php $pageTitle='Alerts'; $activePage='alerts'; $pageScripts=['public/assets/js/alerts.js']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>
<section class="app-page-hero alerts-hero">
  <div><span class="eyebrow">Triage</span><h2>Alerts</h2><p>Review clinical and device alerts by severity, status and patient scope.</p></div>
</section>
<article class="card-soft filter-card"><div class="toolbar"><select id="severityFilter" class="form-select"><option value="">All severities</option><option value="red">Red</option><option value="yellow">Yellow</option><option value="green">Green</option></select><select id="statusFilter" class="form-select"><option value="open">Open</option><option value="acknowledged">Acknowledged</option><option value="escalated">Escalated</option><option value="resolved">Resolved</option><option value="">All statuses</option></select></div></article>
<article class="card-soft table-card"><div class="section-title"><span>Alert Queue</span><span class="muted">Backend permission enforced</span></div><div id="alertsTable" class="scroll-panel"></div></article>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
