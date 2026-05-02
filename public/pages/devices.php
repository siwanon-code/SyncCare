<?php $pageTitle='Devices'; $activePage='devices'; $pageScripts=['public/assets/js/devices.js']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>
<section class="app-page-hero devices-hero">
  <div><span class="eyebrow">IoT Fleet</span><h2>Smart Watch Devices</h2><p>Track registered watches, assignment status, battery level and last connectivity.</p></div>
  <?php if (($currentUser['role'] ?? '') === 'admin'): ?><a class="btn btn-light" href="assign-device.php"><i class="bi bi-link-45deg"></i> Assign Device</a><?php endif; ?>
</section>
<article class="card-soft table-card"><div class="section-title"><span>Device Inventory</span><span class="muted">Live device scope</span></div><div class="table-responsive"><table class="table align-middle"><thead><tr><th>Device</th><th>MAC</th><th>Status</th><th>Patient</th><th>Battery</th><th>Last seen</th><th></th></tr></thead><tbody id="devicesBody"></tbody></table></div></article>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
