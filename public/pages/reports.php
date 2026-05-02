<?php $pageTitle='Reports'; $activePage='reports'; $pageScripts=['public/assets/js/reports.js?v=20260428-report-ui']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>

<section class="report-hero">
  <div>
    <span class="eyebrow">Clinical Report</span>
    <h2>Vital History</h2>
    <p>Review patient vitals, trend quality, activity and device battery history in one focused report workspace.</p>
  </div>
  <div class="report-hero-badge">
    <i class="bi bi-clipboard2-pulse"></i>
    <span id="reportRangeLabel">Last 7 days</span>
  </div>
</section>

<article class="card-soft report-filter-card">
  <form id="reportForm" class="report-filter-form">
    <div class="filter-field patient-field">
      <label for="reportPatient">Patient</label>
      <select class="form-select" id="reportPatient"></select>
    </div>
    <div class="filter-field">
      <label for="dateFrom">From</label>
      <input class="form-control" type="date" id="dateFrom">
    </div>
    <div class="filter-field">
      <label for="dateTo">To</label>
      <input class="form-control" type="date" id="dateTo">
    </div>
    <div class="filter-actions">
      <button class="btn btn-outline-primary" type="button" data-range="1d">24H</button>
      <button class="btn btn-outline-primary" type="button" data-range="7d">7D</button>
      <button class="btn btn-outline-primary" type="button" data-range="30d">30D</button>
      <button class="btn btn-primary" type="submit"><i class="bi bi-search"></i> Generate</button>
    </div>
  </form>
</article>

<section class="report-summary-grid" id="reportSummary"></section>

<section class="report-layout">
  <article class="card-soft report-chart-card">
    <div class="section-title">
      <span>Vital Trends</span>
      <span class="muted" id="reportPointCount">0 records</span>
    </div>
    <canvas id="reportChart"></canvas>
  </article>

  <aside class="card-soft report-insight-card">
    <div class="section-title"><span>Report Insights</span><span class="status-pill green" id="reportStatus">Normal</span></div>
    <div id="reportInsights"></div>
  </aside>
</section>

<article class="card-soft mt-4 report-table-card">
  <div class="section-title">
    <span>Vital History Log</span>
    <button class="btn btn-sm btn-outline-primary" id="printReportBtn" type="button"><i class="bi bi-printer"></i> Print</button>
  </div>
  <div class="table-responsive">
    <table class="table align-middle report-table">
      <thead><tr><th>Time</th><th>Heart Rate</th><th>SpO2</th><th>Temp</th><th>Battery</th><th>Motion</th><th>Status</th></tr></thead>
      <tbody id="reportBody"></tbody>
    </table>
  </div>
</article>

<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
