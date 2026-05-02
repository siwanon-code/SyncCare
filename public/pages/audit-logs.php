<?php $requiredRoles=['admin']; $pageTitle='Audit Logs'; $activePage='audit'; $pageScripts=['public/assets/js/audit-logs.js?v=20260428-auditpdf']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>
<section class="app-page-hero users-hero"><div><span class="eyebrow">Compliance</span><h2>Audit Logs</h2><p>Review important system actions and export filtered audit evidence as PDF.</p></div></section>
<article class="card-soft">
  <div class="section-title"><span>Audit Logs</span><span class="muted">Read only</span></div>
  <form id="auditExportForm" class="audit-export-form" autocomplete="off">
    <div class="export-field">
      <label for="auditScope">Export PDF</label>
      <select id="auditScope" class="form-select">
        <option value="all">ทั้งหมด</option>
        <option value="date">เฉพาะวัน</option>
        <option value="month">เฉพาะเดือน</option>
        <option value="year">เฉพาะปี</option>
      </select>
    </div>
    <div class="export-field audit-filter audit-date d-none">
      <label for="auditDate">วัน</label>
      <input id="auditDate" type="date" class="form-control">
    </div>
    <div class="export-field audit-filter audit-month d-none">
      <label for="auditMonth">เดือน</label>
      <input id="auditMonth" type="month" class="form-control">
    </div>
    <div class="export-field audit-filter audit-year d-none">
      <label for="auditYear">ปี</label>
      <input id="auditYear" type="number" class="form-control" min="2000" max="2100" step="1" placeholder="2026">
    </div>
    <div class="export-actions">
      <button type="button" id="auditApplyFilter" class="btn btn-outline-primary"><i class="bi bi-filter"></i> Filter</button>
      <button type="submit" class="btn btn-primary"><i class="bi bi-file-earmark-pdf"></i> Export PDF</button>
    </div>
  </form>
  <div class="table-responsive"><table class="table align-middle"><thead><tr><th>Time</th><th>User</th><th>Role</th><th>Action</th><th>Description</th><th>IP</th></tr></thead><tbody id="auditBody"></tbody></table></div>
</article>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
