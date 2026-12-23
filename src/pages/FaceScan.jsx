import { useCallback, useEffect, useRef, useState } from 'react';
import { FaceLandmarker } from '@mediapipe/tasks-vision';
import loader from '@mediapipe/tasks-vision/vision_wasm_internal.js?url';
import wasm from '@mediapipe/tasks-vision/vision_wasm_internal.wasm?url';
import model from '../assets/face_landmarker.task?url';
import { useMaxxing } from '../hooks/useMaxxing';
import { TRACKS, EVIDENCE } from '../data/maxxing';
import { SCAN_MS, SPOTS, stepAt, framing, readFrame, results } from '../lib/faceScan';

const LINES = ['LIPS', 'LEFT_EYE', 'RIGHT_EYE', 'LEFT_EYEBROW', 'RIGHT_EYEBROW', 'FACE_OVAL'].flatMap((k) => FaceLandmarker[`FACE_LANDMARKS_${k}`]);
const MESH = FaceLandmarker.FACE_LANDMARKS_TESSELATION;
const HABITS = TRACKS.looks.habits;

async function loadModel() {
  const make = (delegate) => FaceLandmarker.createFromOptions({ wasmLoaderPath: loader, wasmBinaryPath: wasm }, { baseOptions: { modelAssetPath: model, delegate }, runningMode: 'VIDEO', numFaces: 2 });
  try { return await make('GPU'); } catch { return make('CPU'); }
}

function trace(ctx, lm, lines, w, h) {
  ctx.beginPath();
  for (const { start, end } of lines) { ctx.moveTo(lm[start].x * w, lm[start].y * h); ctx.lineTo(lm[end].x * w, lm[end].y * h); }
  ctx.stroke();
}

const CAMERA = {
  NotAllowedError: 'The camera is blocked. Allow it for this site in your browser settings, then try again.',
  NotFoundError: 'No camera found on this device.',
  NotReadableError: 'Another app is using the camera. Close it and try again.',
};

// The take, played back as a line drawing. No photo is kept, only the lines.
function Take({ frames, found }) {
  const ref = useRef(null);
  useEffect(() => {
    const canvas = ref.current, ctx = canvas.getContext('2d');
    const xs = frames.flatMap((f) => f.lm.map((p) => p.x * f.w)), ys = frames.flatMap((f) => f.lm.map((p) => p.y * f.h));
    const min = (a) => a.reduce((m, v) => Math.min(m, v)), max = (a) => a.reduce((m, v) => Math.max(m, v));
    const x0 = min(xs), y0 = min(ys), size = Math.max(max(xs) - x0, max(ys) - y0), W = 600, pad = 40, k = (W - pad * 2) / size;
    const offX = (W - (max(xs) - x0) * k) / 2;
    canvas.width = canvas.height = W;
    const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
    const begin = performance.now(), length = frames[frames.length - 1].t || 1;
    let raf;
    const draw = (now) => {
      const t = still ? 0 : (now - begin) % length;
      const f = frames.find((x) => x.t >= t) || frames[0];
      const lm = f.lm.map((p) => ({ x: W - offX - (p.x * f.w - x0) * k, y: pad + (p.y * f.h - y0) * k })); // mirrored, like the preview
      ctx.clearRect(0, 0, W, W);
      ctx.strokeStyle = ctx.fillStyle = getComputedStyle(canvas).color;
      ctx.lineCap = 'round';
      ctx.globalAlpha = 0.18; ctx.lineWidth = 1; trace(ctx, lm, MESH, 1, 1);
      ctx.globalAlpha = 1; ctx.lineWidth = 4; trace(ctx, lm, LINES, 1, 1);
      found.forEach((r, n) => r.spots.forEach((s) => {
        const p = lm[SPOTS[s]];
        ctx.fillStyle = '#c2185b'; ctx.beginPath(); ctx.arc(p.x, p.y, 17, 0, 7); ctx.fill();
        ctx.fillStyle = '#fff'; ctx.font = '700 22px sans-serif'; ctx.textAlign = 'center'; ctx.textBaseline = 'middle'; ctx.fillText(n + 1, p.x, p.y + 1);
      }));
      if (!still) raf = requestAnimationFrame(draw);
    };
    draw(begin);
    return () => cancelAnimationFrame(raf);
  }, [frames, found]);
  return <canvas ref={ref} className="fs-take" role="img" aria-label="Your scan, played back as a line drawing" />;
}

function Pick({ habit, m }) {
  const picked = m.plan.includes(habit.id);
  return (
    <button type="button" className="fs-pick" disabled={picked || m.full} onClick={() => m.add(habit.id)}>
      {picked ? 'In your day' : m.full ? 'Your day is full' : 'Add to my day'}
    </button>
  );
}

function Results({ take, again }) {
  const m = useMaxxing('looks');
  const [{ found, light, shape, turned }] = useState(take.out);
  const [next] = useState(() => !found.length && ['cardio', 'strength', 'diet', 'sleep'].map((id) => HABITS.find((h) => h.id === id)).find((h) => !m.plan.includes(h.id)));
  const cut = HABITS.find((h) => h.id === 'hairstyle');
  return (
    <>
      <section className="sum-section sum-card"><Take frames={take.frames} found={found} /></section>
      <section className="sum-section">
        <div className="sum-head"><h2>{found.length ? 'What you could work on' : light ? 'Try better light' : 'Nothing stood out'}</h2></div>
        {light && <p className="sum-card fs-light">{light}</p>}
        <ol className="fs-found">
          {found.map((r, n) => {
            const habit = HABITS.find((h) => h.id === r.habit);
            return (
              <li key={r.id} className="sum-card">
                <h3><i>{n + 1}</i>{r.title}</h3>
                <p>{r.why}</p>
                <p className="fs-do"><b>Start with</b>{habit.steps[0]}.</p>
                <Pick habit={habit} m={m} />
              </li>
            );
          })}
          {next && (
            <li className="sum-card">
              <h3>{next.title}</h3>
              <p>Not from your scan. It has strong evidence for just about everyone. {next.summary}</p>
              <Pick habit={next} m={m} />
            </li>
          )}
        </ol>
      </section>
      <section className="sum-section">
        <div className="sum-head"><h2>For your barber</h2></div>
        <div className="sum-card fs-shape"><h3>{shape.title}</h3><p>{shape.tip} {EVIDENCE[cut.evidence]}, not a rule.</p></div>
      </section>
      <button type="button" className="sum-log" onClick={again}>Scan again</button>
      <p className="mx-fine fs-fine">{turned ? '' : 'You didn’t turn both ways, so this is mostly from the front. '}A camera can be wrong, and it misses redness on darker skin. This is not a medical check. If something on your skin changes, bleeds or won&rsquo;t heal, see a doctor.</p>
    </>
  );
}

export default function FaceScan() {
  const video = useRef(null), overlay = useRef(null), run = useRef({ phase: 'off' });
  const [phase, setPhaseState] = useState('off'); // off, loading, ready, count, scan, done
  const [hint, setHint] = useState('');
  const [left, setLeft] = useState(0);
  const [error, setError] = useState('');
  const [take, setTake] = useState(null);
  const setPhase = (p) => { run.current.phase = p; setPhaseState(p); };

  const stop = useCallback(() => {
    const r = run.current;
    r.id = null;
    cancelAnimationFrame(r.raf);
    r.stream?.getTracks().forEach((t) => t.stop());
    r.model?.close();
    r.stream = r.model = null;
  }, []);
  useEffect(() => {
    const hide = () => { if (document.hidden && !['off', 'done'].includes(run.current.phase)) { stop(); setPhase('off'); } };
    document.addEventListener('visibilitychange', hide);
    return () => { document.removeEventListener('visibilitychange', hide); stop(); };
  }, [stop]);

  const start = async () => {
    const r = run.current, id = (r.id = {});
    setError(''); setTake(null); setHint(''); setPhase('loading');
    let stream, landmarker;
    try {
      if (!navigator.mediaDevices?.getUserMedia) throw new DOMException('', 'NotFoundError');
      stream = await navigator.mediaDevices.getUserMedia({ audio: false, video: { facingMode: 'user', width: { ideal: 1280 }, height: { ideal: 720 } } });
      if (r.id === id) { video.current.srcObject = stream; await video.current.play(); landmarker = await loadModel(); }
    } catch (e) {
      stream?.getTracks().forEach((t) => t.stop());
      if (r.id === id) { setPhase('off'); setError(CAMERA[e?.name] || 'The scanner didn’t load. Check your connection and try again.'); }
      return;
    }
    if (r.id !== id) { stream.getTracks().forEach((t) => t.stop()); landmarker?.close(); return; } // left the page while it loaded
    Object.assign(r, { stream, model: landmarker, samples: [], frames: [], ms: 0, seen: -1, last: 0 });
    setPhase('ready');
    r.raf = requestAnimationFrame(tick);
  };

  function tick(now) {
    const r = run.current, v = video.current, c = overlay.current;
    if (!r.model || !v || !c) return;
    r.raf = requestAnimationFrame(tick);
    if (v.currentTime === r.seen || !v.videoWidth) return;
    r.seen = v.currentTime;
    const w = v.videoWidth, h = v.videoHeight, faces = r.model.detectForVideo(v, now).faceLandmarks;
    const step = Math.min(now - r.last, 100), problem = framing(faces), lm = faces[0];
    r.last = now;
    if (c.width !== w || c.height !== h) { c.width = w; c.height = h; }
    const ctx = c.getContext('2d');
    ctx.clearRect(0, 0, w, h);
    if (lm) {
      ctx.strokeStyle = '#fff';
      ctx.globalAlpha = 0.3; ctx.lineWidth = w / 900; trace(ctx, lm, MESH, w, h);
      ctx.globalAlpha = 1; ctx.lineWidth = w / 320; trace(ctx, lm, LINES, w, h);
    }
    if (r.phase === 'count' && now >= r.go) setPhase('scan');
    setHint(problem || (r.phase === 'scan' ? stepAt(r.ms).say : r.phase === 'count' ? 'Hold still' : 'Ready when you are'));
    if (r.phase === 'count') setLeft(Math.max(1, Math.ceil((r.go - now) / 1000)));
    if (r.phase !== 'scan' || problem) return; // the clock waits while the face is out of frame
    r.ms += step;
    setLeft(r.ms / SCAN_MS);
    r.frames.push({ t: r.ms, w, h, lm: lm.map(({ x, y }) => ({ x, y })) });
    const xs = lm.map((p) => p.x), ys = lm.map((p) => p.y), x = Math.max(0, Math.min(...xs)), y = Math.max(0, Math.min(...ys));
    const box = { x, y, w: Math.min(1, Math.max(...xs)) - x, h: Math.min(1, Math.max(...ys)) - y };
    r.pad ||= document.createElement('canvas').getContext('2d', { willReadFrequently: true });
    const W = 240, H = Math.round(W * (box.h * h) / (box.w * w));
    r.pad.canvas.width = W; r.pad.canvas.height = H;
    r.pad.drawImage(v, box.x * w, box.y * h, box.w * w, box.h * h, 0, 0, W, H);
    r.samples.push(readFrame(lm, r.pad.getImageData(0, 0, W, H), box, w, h));
    if (r.ms < SCAN_MS) return;
    const out = results(r.samples), frames = r.frames;
    stop();
    if (out) { setTake({ out, frames }); setPhase('done'); }
    else { setPhase('off'); setError('That one didn’t catch you facing the camera. Start by looking straight ahead.'); }
  }

  const live = !['off', 'done'].includes(phase);
  const record = () => { if (phase !== 'ready') return; run.current.go = performance.now() + 3000; setLeft(3); setPhase('count'); };

  if (phase === 'done') return <main className="page summary"><h1 className="sum-title">Face scan</h1><Results take={take} again={start} /></main>;
  return (
    <main className="page summary">
      <h1 className="sum-title mx-title">Face scan</h1>
      <p className="mx-intro">Five seconds, then a few things to work on. No score.</p>
      <div className={`fs-stage${live ? ' on' : ''}`}>
        <video ref={video} playsInline muted aria-hidden="true" />
        <canvas ref={overlay} aria-hidden="true" />
        {live && phase !== 'loading' && <p className="fs-hint" role="status">{hint}</p>}
        {phase === 'count' && <b className="fs-count" aria-hidden="true">{left}</b>}
        {!live && <button type="button" className="lp-btn fs-start" onClick={start}>Turn on camera</button>}
        {phase === 'loading' && <p className="fs-hint" role="status">Getting ready</p>}
        {live && phase !== 'loading' && (
          <button type="button" className={`fs-rec ${phase}`} disabled={phase !== 'ready' || hint !== 'Ready when you are'} onClick={record} aria-label="Start the five-second scan" style={{ '--done': phase === 'scan' ? left : 0 }}><i /></button>
        )}
      </div>
      {error && <p className="fs-error" role="alert">{error}</p>}
      <p className="mx-fine fs-fine">It runs on this device. No picture or video is saved or sent.</p>
    </main>
  );
}
