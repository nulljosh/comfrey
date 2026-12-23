import { useEffect, useRef } from 'react';

const STEP = 3; // one dot every 3 px, 2 px wide
const BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
const LOOP = 7000; // one heartbeat trace across the page
const FLOWERS = [[0.07, 0.56], [0.24, 0.74], [0.43, 0.94], [0.62, 0.68], [0.79, 0.86], [0.94, 0.6]]; // across, height
const FEW = [[0.18, 0.56], [0.52, 0.82], [0.85, 0.62]]; // a phone

// One heartbeat, 0 to 1 across: a small bump, the spike, a rounder bump.
const bump = (u, at, wide) => Math.exp(-(((u - at) / wide) ** 2));
const beat = (u) => 0.12 * bump(u, 0.2, 0.04) - 0.14 * bump(u, 0.31, 0.012) + bump(u, 0.35, 0.016) - 0.26 * bump(u, 0.39, 0.014) + 0.2 * bump(u, 0.6, 0.06);

// The page closes on a picture in square dots: a heartbeat runs through a row of flowers, and each one beats as it passes.
export default function FooterPulse() {
  const ref = useRef(null);
  useEffect(() => {
    const canvas = ref.current;
    const ctx = canvas?.getContext?.('2d');
    if (!ctx) return undefined;
    const art = new Image();
    const s = document.createElement('canvas').getContext('2d', { willReadFrequently: true });
    const still = matchMedia('(prefers-reduced-motion: reduce)');
    let raf = 0, last = 0;
    const draw = (now) => {
      const { width, height } = canvas.getBoundingClientRect();
      const w = Math.ceil(width / STEP), h = Math.ceil(height / STEP);
      if (!art.naturalWidth || !w || !h) return;
      if (s.canvas.width !== w || s.canvas.height !== h) { s.canvas.width = w; s.canvas.height = h; canvas.width = w * STEP; canvas.height = h * STEP; }
      const calm = still.matches;
      const head = calm ? w * 2 : ((now % LOOP) / LOOP) * w * 1.35;
      s.clearRect(0, 0, w, h);
      const every = Math.max(70, w / 6), y = (x) => h * (0.6 - 0.5 * beat((x % every) / every));
      s.lineWidth = 2;
      for (let x = 0; x < w; x++) {
        const behind = head - x;
        s.globalAlpha = calm ? 0.7 : behind < 0 ? 0.16 : Math.max(0.16, 1 - behind / (w * 0.4));
        s.beginPath(); s.moveTo(x, y(x)); s.lineTo(x + 1, y(x + 1)); s.stroke();
      }
      s.globalAlpha = 1;
      for (const [at, tall] of w < 200 ? FEW : FLOWERS) {
        const x = at * w, past = head - x;
        const pulse = calm || past < -5 ? 0 : 0.16 * Math.min(1, (past + 5) / 5) * Math.exp(-Math.max(0, past) / 18);
        const fh = h * tall * (1 + pulse), fw = fh * art.naturalWidth / art.naturalHeight;
        s.save();
        s.translate(x, h); s.rotate(calm ? 0 : Math.sin(now / 1400 + at * 9) * 0.03);
        s.globalCompositeOperation = 'destination-out'; s.drawImage(art, -fw / 2, -fh, fw, fh); // the line passes behind
        s.globalCompositeOperation = 'source-over'; s.drawImage(art, -fw / 2, -fh, fw, fh);
        s.restore();
      }
      const px = s.getImageData(0, 0, w, h).data;
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      ctx.fillStyle = getComputedStyle(canvas).color;
      for (let py = 0; py < h; py++) for (let x = 0; x < w; x++) {
        const i = (py * w + x) * 4;
        const ink = (px[i + 3] / 255) * (1.1 - (px[i] * 0.3 + px[i + 1] * 0.59 + px[i + 2] * 0.11) / 255);
        if (ink > (BAYER[(py % 4) * 4 + (x % 4)] + 0.5) / 16) ctx.fillRect(x * STEP, py * STEP, 2, 2);
      }
    };
    const tick = (now) => { raf = requestAnimationFrame(tick); if (now - last > 45) { last = now; draw(now); } };
    // It only runs while it is on screen, and holds still with Reduce Motion on.
    let seen = false;
    const play = () => { cancelAnimationFrame(raf); if (seen && !still.matches) raf = requestAnimationFrame(tick); else draw(0); };
    const view = new IntersectionObserver(([e]) => { seen = e.isIntersecting; play(); });
    const redraw = () => draw(last);
    const size = new ResizeObserver(redraw);
    const theme = new MutationObserver(redraw);
    art.onload = play;
    art.src = '/bloom.svg';
    view.observe(canvas); size.observe(canvas);
    theme.observe(document.documentElement, { attributes: true, attributeFilter: ['data-theme'] });
    still.addEventListener('change', play);
    return () => { cancelAnimationFrame(raf); view.disconnect(); size.disconnect(); theme.disconnect(); still.removeEventListener('change', play); };
  }, []);
  return <canvas ref={ref} className="lp-pulse" aria-hidden="true" />;
}
