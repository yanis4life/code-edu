let ctx = null;

function audioContext() {
  if (!ctx) {
    const Ctor = window.AudioContext || window.webkitAudioContext;
    if (!Ctor) return null;
    ctx = new Ctor();
  }
  if (ctx.state === 'suspended') ctx.resume();
  return ctx;
}

function tone(freq, startAt, duration, type = 'sine', gainValue = 0.08) {
  const ac = audioContext();
  if (!ac) return;
  const osc = ac.createOscillator();
  const gain = ac.createGain();
  osc.type = type;
  osc.frequency.value = freq;
  gain.gain.setValueAtTime(0.0001, ac.currentTime + startAt);
  gain.gain.exponentialRampToValueAtTime(gainValue, ac.currentTime + startAt + 0.02);
  gain.gain.exponentialRampToValueAtTime(0.0001, ac.currentTime + startAt + duration);
  osc.connect(gain).connect(ac.destination);
  osc.start(ac.currentTime + startAt);
  osc.stop(ac.currentTime + startAt + duration + 0.05);
}

export function playCorrect() {
  tone(523.25, 0, 0.12);
  tone(659.25, 0.09, 0.14);
  tone(783.99, 0.18, 0.2);
}

export function playWrong() {
  tone(220, 0, 0.18, 'square', 0.05);
  tone(174.61, 0.12, 0.24, 'square', 0.05);
}

export function playLevelUp() {
  tone(523.25, 0, 0.1);
  tone(659.25, 0.08, 0.1);
  tone(783.99, 0.16, 0.1);
  tone(1046.5, 0.24, 0.28);
}

export function playClick() {
  tone(880, 0, 0.04, 'triangle', 0.03);
}
