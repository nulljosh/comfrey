import { useEffect, useRef } from 'react';

const STEP = 3; // one dot every 3 px, 2 px wide
const BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];

// Joshua Tree closes its page on a picture in square dots, one ink on the page's own paper. This is ours: a row of comfrey.
export default function FooterFlowers() {
  const ref = useRef(null);
  useEffect(() => {
    const canvas = ref.current;
    const ctx = canvas?.getContext?.('2d');
    if (!ctx) return undefined;
    const art = new Image();
    const draw = () => {
      if (!art.naturalWidth) return;
      const { width, height } = canvas.getBoundingClientRect();
      const w = Math.ceil(width / STEP), h = Math.ceil(height / STEP);
      const small = Object.assign(document.createElement('canvas'), { width: w, height: h });
      const s = small.getContext('2d', { willReadFrequently: true });
      const scale = h / art.naturalHeight;
      s.drawImage(art, (w - art.naturalWidth * scale) / 2, 0, art.naturalWidth * scale, h);
      const px = s.getImageData(0, 0, w, h).data;
      canvas.width = w * STEP; canvas.height = h * STEP;
      ctx.fillStyle = getComputedStyle(canvas).color;
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const i = (y * w + x) * 4;
        const ink = (px[i + 3] / 255) * (1.1 - (px[i] * 0.3 + px[i + 1] * 0.59 + px[i + 2] * 0.11) / 255);
        if (ink > (BAYER[(y % 4) * 4 + (x % 4)] + 0.5) / 16) ctx.fillRect(x * STEP, y * STEP, 2, 2);
      }
    };
    art.onload = draw;
    art.src = '/footer.svg';
    const size = new ResizeObserver(draw);
    size.observe(canvas);
    const theme = new MutationObserver(draw);
    theme.observe(document.documentElement, { attributes: true, attributeFilter: ['data-theme'] });
    return () => { size.disconnect(); theme.disconnect(); };
  }, []);
  return <canvas ref={ref} className="lp-flowers" aria-hidden="true" />;
}
