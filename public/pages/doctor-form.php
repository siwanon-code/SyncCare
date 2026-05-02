<?php $requiredRoles=['admin']; $pageTitle='Doctor Form'; $activePage='doctors'; $pageScripts=['public/assets/js/admin-form.js']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>
<section class="app-page-hero staff-hero"><div><span class="eyebrow">Admin Management</span><h2>Doctor Form</h2><p>Create or update doctor account, personal information and professional profile.</p></div></section>
<form class="admin-form polished-form" data-kind="doctors"><div id="formMessage"></div><?php $role='doctor'; require dirname(__DIR__, 2) . '/app/Views/layout/person_form_fields.php'; ?><button class="btn btn-primary mt-3" type="submit"><i class="bi bi-check2-circle"></i> Save Doctor</button></form>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
