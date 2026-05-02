const rtcSession = window.SyncCareTelemedicineSession || {};
let localStream = null;
let peer = null;
let pollingTimer = null;
let lastSignalId = 0;
let callStarted = false;
let pendingCandidates = [];
let receivedOffer = false;

const rtcConfig = {
  iceServers: [
    { urls: 'stun:stun.l.google.com:19302' },
    { urls: 'stun:stun1.l.google.com:19302' }
  ]
};

function setCallState(text, type = 'yellow') {
  const el = document.getElementById('callState');
  el.className = `status-pill ${type}`;
  el.textContent = text;
}

async function ensureMedia() {
  if (localStream) return localStream;
  localStream = await navigator.mediaDevices.getUserMedia({ video: true, audio: true });
  document.getElementById('localVideo').srcObject = localStream;
  return localStream;
}

function createPeer() {
  if (peer) return peer;
  peer = new RTCPeerConnection(rtcConfig);
  peer.onicecandidate = event => {
    if (event.candidate) sendSignal('candidate', event.candidate.toJSON());
  };
  peer.ontrack = event => {
    document.getElementById('remoteVideo').srcObject = event.streams[0];
    document.getElementById('remotePlaceholder').classList.add('d-none');
    setCallState('Connected', 'connected');
  };
  peer.onconnectionstatechange = () => {
    if (peer.connectionState === 'connected') setCallState('Connected', 'connected');
    if (['failed', 'disconnected'].includes(peer.connectionState)) setCallState('Reconnecting', 'yellow');
    if (peer.connectionState === 'closed') setCallState('Ended', 'red');
  };
  localStream.getTracks().forEach(track => peer.addTrack(track, localStream));
  return peer;
}

async function sendSignal(type, payload) {
  return apiPost('api/telemedicine_signal.php', {
    session_id: Number(rtcSession.id),
    type,
    payload
  });
}

async function pollSignals() {
  const res = await apiGet(`api/telemedicine_signal.php?session_id=${Number(rtcSession.id)}&after_id=${lastSignalId}`);
  if (!res.success) {
    setCallState(res.message || 'Signal error', 'red');
    return;
  }

  for (const signal of res.signals || []) {
    lastSignalId = Math.max(lastSignalId, Number(signal.id));
    await handleSignal(signal);
  }
}

async function handleSignal(signal) {
  await ensureMedia();
  const pc = createPeer();

  if (signal.signal_type === 'offer') {
    receivedOffer = true;
    await pc.setRemoteDescription(new RTCSessionDescription(signal.payload));
    await flushPendingCandidates();
    const answer = await pc.createAnswer();
    await pc.setLocalDescription(answer);
    await sendSignal('answer', answer);
    setCallState('Answer sent', 'yellow');
  }

  if (signal.signal_type === 'answer') {
    if (!pc.currentRemoteDescription) {
      await pc.setRemoteDescription(new RTCSessionDescription(signal.payload));
      await flushPendingCandidates();
      setCallState('Connecting', 'yellow');
    }
  }

  if (signal.signal_type === 'candidate') {
    if (pc.remoteDescription) {
      await addCandidate(signal.payload);
    } else {
      pendingCandidates.push(signal.payload);
    }
  }

  if (signal.signal_type === 'leave') {
    setCallState('Remote left', 'red');
    document.getElementById('remotePlaceholder').classList.remove('d-none');
  }
}

async function addCandidate(payload) {
  try {
    await peer.addIceCandidate(new RTCIceCandidate(payload));
  } catch (error) {
    console.warn('ICE candidate error', error);
  }
}

async function flushPendingCandidates() {
  const items = pendingCandidates;
  pendingCandidates = [];
  for (const payload of items) {
    await addCandidate(payload);
  }
}

async function startOrJoinCall() {
  if (callStarted) return;
  if (!navigator.mediaDevices?.getUserMedia) {
    showToast('Browser นี้ไม่รองรับกล้อง/ไมค์สำหรับ WebRTC', 'danger');
    return;
  }

  try {
    callStarted = true;
    setCallState('Starting camera', 'yellow');
    await ensureMedia();
    const pc = createPeer();
    pollingTimer = setInterval(pollSignals, 1500);
    await pollSignals();

    if (!receivedOffer && !pc.currentRemoteDescription) {
      await apiPost('api/telemedicine_sessions.php', { action: 'start', session_id: Number(rtcSession.id) });
      await apiPost('api/telemedicine_signal.php', { action: 'clear', session_id: Number(rtcSession.id) });
      const offer = await pc.createOffer();
      await pc.setLocalDescription(offer);
      await sendSignal('offer', offer);
      setCallState('Calling', 'yellow');
    } else {
      setCallState('Joining call', 'yellow');
    }
  } catch (error) {
    callStarted = false;
    setCallState('Camera blocked', 'red');
    showToast(error.message || 'Cannot access camera/microphone', 'danger');
  }
}

function toggleMic() {
  const track = localStream?.getAudioTracks()[0];
  if (!track) return;
  track.enabled = !track.enabled;
  document.querySelector('#toggleMicBtn i').className = track.enabled ? 'bi bi-mic' : 'bi bi-mic-mute';
}

function toggleCamera() {
  const track = localStream?.getVideoTracks()[0];
  if (!track) return;
  track.enabled = !track.enabled;
  document.querySelector('#toggleCameraBtn i').className = track.enabled ? 'bi bi-camera-video' : 'bi bi-camera-video-off';
}

async function hangup() {
  if (pollingTimer) clearInterval(pollingTimer);
  pollingTimer = null;
  await sendSignal('leave', { left_at: new Date().toISOString() });
  peer?.close();
  peer = null;
  pendingCandidates = [];
  receivedOffer = false;
  localStream?.getTracks().forEach(track => track.stop());
  localStream = null;
  callStarted = false;
  document.getElementById('localVideo').srcObject = null;
  document.getElementById('remoteVideo').srcObject = null;
  document.getElementById('remotePlaceholder').classList.remove('d-none');
  setCallState('Ended', 'red');
}

document.addEventListener('DOMContentLoaded', () => {
  document.getElementById('startCallBtn').addEventListener('click', startOrJoinCall);
  document.getElementById('toggleMicBtn').addEventListener('click', toggleMic);
  document.getElementById('toggleCameraBtn').addEventListener('click', toggleCamera);
  document.getElementById('hangupBtn').addEventListener('click', hangup);
});
