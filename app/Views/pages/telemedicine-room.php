<?php require __DIR__ . '/../layout/layout_top.php'; ?>
<script>
window.SyncCareTelemedicineSession = <?= json_encode($session, JSON_UNESCAPED_UNICODE) ?>;
</script>

<section class="telemedicine-room">
  <article class="video-stage card-soft">
    <div class="remote-video-wrap">
      <video id="remoteVideo" autoplay playsinline></video>
      <div id="remotePlaceholder" class="video-placeholder">
        <i class="bi bi-person-video3"></i>
        <strong>Waiting for remote participant</strong>
        <span>Open this room as doctor and patient to start the call.</span>
      </div>
    </div>
    <video id="localVideo" autoplay playsinline muted></video>
    <div class="call-status">
      <span id="callState" class="status-pill yellow">Ready</span>
      <span><?= e($session['patient_name'] ?? '') ?> with <?= e($session['doctor_name'] ?? '') ?></span>
    </div>
    <div class="call-toolbar">
      <button class="icon-btn" id="startCallBtn" type="button" title="Start / Join"><i class="bi bi-telephone-outbound"></i></button>
      <button class="icon-btn" id="toggleMicBtn" type="button" title="Mute microphone"><i class="bi bi-mic"></i></button>
      <button class="icon-btn" id="toggleCameraBtn" type="button" title="Turn camera off"><i class="bi bi-camera-video"></i></button>
      <button class="icon-btn call-end" id="hangupBtn" type="button" title="End call"><i class="bi bi-telephone-x"></i></button>
    </div>
  </article>

  <aside class="card-soft session-side">
    <div class="section-title"><span>Consultation</span><span class="status-pill connected"><?= e($session['session_status'] ?? '') ?></span></div>
    <h3><?= e($session['session_title'] ?? 'Remote consultation') ?></h3>
    <dl class="session-meta">
      <div><dt>Patient</dt><dd><?= e($session['patient_name'] ?? '') ?></dd></div>
      <div><dt>Patient ID</dt><dd><?= e($session['patient_code'] ?? '') ?></dd></div>
      <div><dt>Doctor</dt><dd><?= e($session['doctor_name'] ?? '') ?></dd></div>
      <div><dt>Scheduled</dt><dd><?= e($session['scheduled_at'] ?? '') ?></dd></div>
    </dl>
    <div class="webrtc-note">
      <strong>WebRTC Network Call</strong>
      <p>ใช้กล้อง/ไมค์จาก browser โดยตรง ผ่าน STUN server. หากใช้งานผ่านอินเทอร์เน็ตจริงและบางเครือข่ายโทรไม่ติด ให้เพิ่ม TURN server.</p>
    </div>
  </aside>
</section>

<?php require __DIR__ . '/../layout/layout_bottom.php'; ?>
