<?php $pageTitle='Telemedicine'; $activePage='telemedicine'; $pageScripts=['public/assets/js/telemedicine.js?v=20260428-webrtc']; require dirname(__DIR__, 2) . '/app/Views/layout/layout_top.php'; ?>
<section class="tele-layout">
  <article class="card-soft consult-room">
    <i class="bi bi-camera-video-fill"></i>
    <h2>Remote Consultation</h2>
    <p>โทรวิดีโอผ่าน Browser ด้วย WebRTC สำหรับผู้ป่วย หมอ และทีมดูแล</p>
    <button class="btn btn-primary" id="refreshSessionsBtn" type="button"><i class="bi bi-arrow-clockwise"></i> Refresh Sessions</button>
  </article>

  <article class="card-soft">
    <div class="section-title"><span>Telemedicine Sessions</span><span class="muted">WebRTC ready</span></div>
    <div id="telemedicineSessions" class="scroll-panel"></div>
  </article>
</section>

<?php if (($currentUser['role'] ?? '') === 'doctor' || ($currentUser['role'] ?? '') === 'admin'): ?>
<section class="card-soft mt-3">
  <div class="section-title"><span>Create Consultation</span><span class="muted">Doctor/Admin only</span></div>
  <form id="createTelemedicineForm" class="report-form">
    <select class="form-select" name="patient_id" id="telePatientSelect" required>
      <option value="">Select patient</option>
    </select>
    <?php if (($currentUser['role'] ?? '') === 'admin'): ?>
      <select class="form-select" name="doctor_id" id="teleDoctorSelect" required>
        <option value="">Select doctor</option>
      </select>
    <?php endif; ?>
    <input class="form-control" name="session_title" placeholder="Session title" value="Remote consultation">
    <input class="form-control" name="scheduled_at" type="datetime-local">
    <button class="btn btn-primary" type="submit"><i class="bi bi-plus-circle"></i> Create Session</button>
  </form>
</section>
<?php endif; ?>
<?php require dirname(__DIR__, 2) . '/app/Views/layout/layout_bottom.php'; ?>
