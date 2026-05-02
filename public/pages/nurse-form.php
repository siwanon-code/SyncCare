<?php $requiredRoles=['admin']; $pageTitle='Nurse Form'; $activePage='nurses'; $pageScripts=['public/assets/js/admin-form.js']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>
<section class="app-page-hero staff-hero nurse"><div><span class="eyebrow">Admin Management</span><h2>Nurse Form</h2><p>Create or update nurse account, personal information and monitoring profile.</p></div></section>
<form class="admin-form polished-form" data-kind="nurses"><div id="formMessage"></div><?php $role='nurse'; require dirname(__DIR__, 2) . '/app/Views/layout/person_form_fields.php'; ?><button class="btn btn-primary mt-3" type="submit"><i class="bi bi-check2-circle"></i> Save Nurse</button></form>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
