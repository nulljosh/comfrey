import { readFileSync } from 'node:fs';
import { describe, it, expect } from 'vitest';
import { results, framing, shapeOf, stepAt, readFrame, SPOTS } from '../lib/faceScan';

const p = (L, a = 12) => ({ L, a });
const plain = { cheekR: p(65), cheekL: p(65), underR: p(62), underL: p(62), forehead: p(66, 10), nose: p(66), yaw: 0, roll: 0, peak: 220, shine: 0, long: 1.18, jaw: 0.78, brow: 0.82 };
const scan = (change = {}) => results(Array.from({ length: 30 }, () => ({ ...plain, ...change })));
const ids = (r) => r.found.map((f) => f.id);

describe('face scan', () => {
  it('finds nothing on an even face, and never gives a score', () => {
    expect(ids(scan())).toEqual([]);
    expect(JSON.stringify(scan())).not.toMatch(/score|rating|attractive/i);
  });
  it('tells different faces different things', () => {
    expect(ids(scan({ underR: p(50), underL: p(50) }))).toEqual(['undereye']);
    expect(ids(scan({ cheekR: p(65, 22), cheekL: p(65, 22) }))).toEqual(['redness']);
    expect(ids(scan({ shine: 0.4, roll: -6 }))).toEqual(['shine', 'tilt']);
  });
  it('leaves skin out in bad light', () => {
    const r = scan({ cheekR: p(75, 30), cheekL: p(45, 30), roll: 9 });
    expect(r.light).toMatch(/brighter/); expect(ids(r)).toEqual(['tilt']);
    expect(scan({ peak: 40, shine: 0.5 }).light).toMatch(/dark/);
  });
  it('one red cheek is the light, not the skin', () => expect(ids(scan({ cheekR: p(65, 25) }))).toEqual([]));
  it('needs frames facing the camera', () => expect(results([{ ...plain, yaw: 0.3 }])).toBeNull());
  it('reads skin colour the same on light and dark faces', () => {
    const lm = Array.from({ length: 478 }, () => ({ x: 0.5, y: 0.5 }));
    Object.assign(lm, { 234: { x: 0, y: 0.5 }, 454: { x: 1, y: 0.5 }, 10: { x: 0.5, y: 0 }, 152: { x: 0.5, y: 1 } });
    lm[SPOTS.underR] = { x: 0.3, y: 0.3 }; lm[SPOTS.cheekR] = { x: 0.3, y: 0.7 };
    for (const skin of [[224, 178, 150], [96, 62, 46]]) {
      const data = new Uint8ClampedArray(100 * 100 * 4);
      for (let i = 0; i < 1e4; i++) data.set([...skin.map((c) => (i < 5000 ? c * 0.7 : c)), 255], i * 4);
      const f = readFrame(lm, { width: 100, height: 100, data }, { x: 0, y: 0, w: 1, h: 1 }, 100, 100);
      expect(1 - f.underR.L / f.cheekR.L).toBeGreaterThan(0.2);
    }
  });
  it('keeps the face library from phoning home', () => {
    // MediaPipe tries to log usage to Google. The page policy is what stops it.
    const connect = readFileSync('public/_headers', 'utf8').match(/connect-src ([^;]*)/)[1];
    expect(connect).toBe("'self' https://api.jaybulb.com");
  });
  it('guides the framing and the turn', () => {
    expect(framing([])).toMatch(/oval/); expect(framing([[], []])).toMatch(/One face/);
    expect([0, 3000, 9000].map((t) => stepAt(t).say)).toEqual(['Look straight ahead', 'Turn a little to your left', 'Now a little to your right']);
    expect(shapeOf({ long: 1.4, jaw: 0.8, brow: 0.8 })).toBe('long');
  });
});
