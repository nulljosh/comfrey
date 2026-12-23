// Reads a five-second face scan. Everything here is plain numbers: where the landmarks are, and the colour of the skin
// under a few of them. House rule: no score, no rating, nothing about bones. Only things a person can change, and only
// comparisons within the same face, because a phone camera can't be trusted on absolute skin colour.
export const SCAN_MS = 5000;
export const STEPS = [
  { until: 2200, say: 'Look straight ahead' },
  { until: 3600, say: 'Turn a little to your left' },
  { until: SCAN_MS, say: 'Now a little to your right' },
];
export const stepAt = (ms) => STEPS.find((s) => ms < s.until) || STEPS[STEPS.length - 1];

// Landmark numbers from MediaPipe's face mesh. "R" is the person's own right.
const RIGHT = 234, LEFT = 454, TOP = 10, CHIN = 152;
export const SPOTS = { cheekR: 50, cheekL: 280, underR: 230, underL: 450, forehead: 151, nose: 4 };
const SHINY = [151, 5, 4];

const median = (a) => { const s = [...a].sort((x, y) => x - y); return s.length ? s[s.length >> 1] : 0; };

// 0 facing the camera, above 0 turned to the person's own left. The nose slides between the sides of the face.
export const yawOf = (lm) => (lm[1].x - lm[RIGHT].x) / (lm[LEFT].x - lm[RIGHT].x) - 0.5;
export const rollOf = (lm, w, h) => Math.atan2((lm[LEFT].y - lm[RIGHT].y) * h, (lm[LEFT].x - lm[RIGHT].x) * w) * 180 / Math.PI;

export function framing(faces) {
  if (!faces?.length) return 'Put your face in the oval';
  if (faces.length > 1) return 'One face at a time';
  const lm = faces[0], tall = lm[CHIN].y - lm[TOP].y, x = (lm[RIGHT].x + lm[LEFT].x) / 2;
  if (tall < 0.28) return 'Come a little closer';
  if (tall > 0.85 || lm[TOP].y < 0 || lm[CHIN].y > 1) return 'Move back a little';
  if (x < 0.25 || x > 0.75) return 'Move to the middle';
  return '';
}

function lab(r, g, b) {
  const lin = (c) => ((c /= 255) <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4);
  const f = (t) => (t > 0.008856 ? Math.cbrt(t) : 7.787 * t + 16 / 116);
  const R = lin(r), G = lin(g), B = lin(b);
  const x = f((0.4124 * R + 0.3576 * G + 0.1805 * B) / 0.9505), y = f(0.2126 * R + 0.7152 * G + 0.0722 * B), z = f((0.0193 * R + 0.1192 * G + 0.9505 * B) / 1.089);
  return [116 * y - 16, 500 * (x - y), 200 * (y - z)];
}

// One frame. `px` is ImageData for the box `box` (in the same 0 to 1 units as the landmarks) around the face.
export function readFrame(lm, px, box, w, h) {
  const at = (i) => [(lm[i].x - box.x) / box.w * px.width, (lm[i].y - box.y) / box.h * px.height];
  const radius = Math.max(3, Math.abs(at(LEFT)[0] - at(RIGHT)[0]) * 0.035);
  const disc = (i) => {
    const [cx, cy] = at(i), out = [];
    for (let y = Math.ceil(cy - radius); y <= cy + radius; y++) for (let x = Math.ceil(cx - radius); x <= cx + radius; x++) {
      if (x < 0 || y < 0 || x >= px.width || y >= px.height || (x - cx) ** 2 + (y - cy) ** 2 > radius ** 2) continue;
      const k = (y * px.width + x) * 4;
      out.push(lab(px.data[k], px.data[k + 1], px.data[k + 2]));
    }
    return out;
  };
  const patch = (i) => { const d = disc(i); return { L: median(d.map((p) => p[0])), a: median(d.map((p) => p[1])) }; };
  const s = Object.fromEntries(Object.entries(SPOTS).map(([k, i]) => [k, patch(i)]));
  const skin = disc(SPOTS.cheekR).concat(disc(SPOTS.cheekL));
  const L = median(skin.map((p) => p[0])), chroma = median(skin.map((p) => Math.hypot(p[1], p[2])));
  const zone = SHINY.flatMap(disc);
  let peak = 0;
  for (let k = 0; k < px.data.length; k += 388) peak = Math.max(peak, px.data[k + 1]);
  const d = (a, b) => Math.hypot((lm[a].x - lm[b].x) * w, (lm[a].y - lm[b].y) * h);
  return {
    ...s, yaw: yawOf(lm), roll: rollOf(lm, w, h), peak,
    // Shine is a reflection: much lighter than the cheeks and washed out.
    shine: zone.filter((p) => p[0] > L + 14 && Math.hypot(p[1], p[2]) < chroma * 0.8).length / (zone.length || 1),
    long: d(TOP, CHIN) / d(RIGHT, LEFT), jaw: d(172, 397) / d(RIGHT, LEFT), brow: d(54, 284) / d(RIGHT, LEFT),
  };
}

const SHAPES = {
  long: ['Longer than wide', 'Width at the sides suits it. Very tall, tight cuts stretch it further. Deeper glasses frames work well.'],
  round: ['About as wide as long', 'Height on top and shorter sides suit it. Angular glasses frames add contrast.'],
  square: ['Strong, wide jaw', 'Short sides and texture on top suit it. Round or oval glasses frames soften it.'],
  heart: ['Wider at the forehead', 'Medium length with some fringe evens it out. Light or rimless frames suit it.'],
  oval: ['Even all round', 'Most cuts suit it, so pick by hair type and how long you want to spend each morning.'],
};
// Cut at about the top and bottom fifth of 22 public domain portraits (2026-12-23). The knob to turn if one shape comes up too often.
export function shapeOf({ long, jaw, brow }) {
  if (long > 1.27) return 'long';
  if (brow - jaw > 0.05) return 'heart';
  if (jaw > 0.825) return 'square';
  return long < 1.18 ? 'round' : 'oval';
}

// `over` is where a reading starts to count: past nine in ten of those same portraits, so an ordinary face reads clean. Order in the results is how far past it the reading is.
const RULES = [
  { id: 'undereye', spots: ['underR', 'underL'], over: 0.09, skin: true, value: (m) => m.under, title: 'Darker under your eyes', habit: 'undereye',
    why: 'The skin there is darker than your cheeks. Short sleep and allergies do it, and so does a light straight above you.' },
  { id: 'redness', spots: ['cheekR', 'cheekL'], over: 5, skin: true, value: (m) => m.red, title: 'Redder cheeks', habit: 'skincare',
    why: 'Your cheeks are redder than your forehead. Sun, hot water and harsh products are common causes. If it stays or stings, ask a pharmacist.' },
  { id: 'shine', spots: ['forehead', 'nose'], over: 0.08, skin: true, value: (m) => m.shine, title: 'Shine on your forehead and nose', habit: 'skincare',
    why: 'Normal, and worse by the afternoon. A gentle cleanser and a light, oil-free moisturizer help more than scrubbing.' },
  { id: 'tilt', spots: ['forehead'], over: 5, value: (m) => Math.abs(m.roll), title: 'Your head leans', habit: 'face-pulls',
    why: 'It tips to one side when you look straight ahead. Check the phone was level first. If it was, a posture reset helps.' },
];

export function results(samples) {
  const front = samples.filter((s) => Math.abs(s.yaw) < 0.09);
  if (front.length < 5) return null;
  const mid = (f, from = front) => median(from.map(f));
  const cheek = (mid((s) => s.cheekR.L) + mid((s) => s.cheekL.L)) / 2;
  // Turning shows each cheek flat to the camera, so those frames count towards that cheek.
  const redR = mid((s) => s.cheekR.a - s.forehead.a, samples.filter((s) => s.yaw > -0.09));
  const redL = mid((s) => s.cheekL.a - s.forehead.a, samples.filter((s) => s.yaw < 0.09));
  const m = {
    under: Math.min(mid((s) => 1 - s.underR.L / s.cheekR.L), mid((s) => 1 - s.underL.L / s.cheekL.L)),
    red: Math.min(redR, redL), // both cheeks, or it's the light
    shine: mid((s) => s.shine), roll: mid((s) => s.roll),
    long: mid((s) => s.long), jaw: mid((s) => s.jaw), brow: mid((s) => s.brow),
  };
  const uneven = Math.abs(mid((s) => s.cheekR.L) - mid((s) => s.cheekL.L)) / cheek > 0.35;
  const dark = mid((s) => s.peak) < 90;
  const light = dark ? 'It was too dark to read your skin. Face a window and scan again.'
    : uneven ? 'One side of your face was much brighter, so skin was left out. Face a window and scan again.' : '';
  const found = RULES.filter((r) => !(light && r.skin) && r.value(m) > r.over).sort((a, b) => b.value(m) / b.over - a.value(m) / a.over).slice(0, 3);
  const shape = shapeOf(m);
  return { found, light, shape: { id: shape, title: SHAPES[shape][0], tip: SHAPES[shape][1] }, m, turned: samples.some((s) => s.yaw > 0.12) && samples.some((s) => s.yaw < -0.12) };
}
