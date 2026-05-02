<?php $pageTitle='Live Monitoring'; $activePage='live'; $pageScripts=['public/assets/js/patients.js']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>
<section class="app-page-hero live-hero"><div><span class="eyebrow">Realtime</span><h2>Live Monitoring</h2><p>Auto-refreshing patient cards with latest vitals, watch connection and risk level.</p></div><span class="hero-live-pill"><i></i> Refresh every 5s</span></section>
<div class="page-scroll-wrap"><div class="grid-list live-grid" id="patientsGrid"></div></div>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
