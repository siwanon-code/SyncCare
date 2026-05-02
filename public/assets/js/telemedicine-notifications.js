let lastTelemedicineCallId = Number(sessionStorage.getItem('synccareLastCallSignalId') || '0');
let telemedicineNotifyTimer = null;

function renderIncomingCall(call) {
  const existing = document.getElementById('incomingCallToast');
  if (existing) existing.remove();

  const roomUrl = call.session_url || `telemedicine-room.php?session_id=${call.session_id}`;
  const caller = call.caller_name || 'Care team';
  const html = `<div id="incomingCallToast" class="incoming-call-toast">
    <div class="incoming-call-icon"><i class="bi bi-camera-video-fill"></i></div>
    <div class="incoming-call-copy">
      <strong>สาย Telemedicine เข้า</strong>
      <span>${esc(caller)} กำลังโทรหา</span>
      <small>${esc(call.session_title || 'Remote consultation')}</small>
    </div>
    <div class="incoming-call-actions">
      <a class="btn btn-success btn-sm" href="${esc(roomUrl)}"><i class="bi bi-telephone-inbound"></i> รับสาย</a>
      <button class="btn btn-outline-secondary btn-sm" type="button" id="dismissIncomingCall">ปิด</button>
    </div>
  </div>`;

  document.body.insertAdjacentHTML('beforeend', html);
  document.getElementById('dismissIncomingCall')?.addEventListener('click', () => {
    document.getElementById('incomingCallToast')?.remove();
  });
}

async function checkTelemedicineIncomingCalls() {
  if (!window.SyncCareUser || location.pathname.endsWith('/telemedicine-room.php')) return;
  const res = await apiGet('api/telemedicine_incoming.php');
  if (!res.success || !(res.calls || []).length) return;

  const call = res.calls[0];
  const signalId = Number(call.signal_id || 0);
  if (signalId <= lastTelemedicineCallId) return;

  lastTelemedicineCallId = signalId;
  sessionStorage.setItem('synccareLastCallSignalId', String(signalId));
  renderIncomingCall(call);
}

document.addEventListener('DOMContentLoaded', () => {
  checkTelemedicineIncomingCalls();
  telemedicineNotifyTimer = setInterval(checkTelemedicineIncomingCalls, 5000);
});
