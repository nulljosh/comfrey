// Drawings for the reflexology maps. Left foot from below, left palm facing you. Zone ids match reflexology.js.
// `at` is where the name sits. Small zones carry it outside the drawing, with a line back to `from`.
const box = (x, y, w, h, r = 8) => `M${x + r},${y}h${w - 2 * r}a${r},${r} 0 0 1 ${r},${r}v${h - 2 * r}a${r},${r} 0 0 1 ${-r},${r}h${2 * r - w}a${r},${r} 0 0 1 ${-r},${-r}v${2 * r - h}a${r},${r} 0 0 1 ${r},${-r}z`;
const oval = (cx, cy, rx, ry = rx) => `M${cx - rx},${cy}a${rx},${ry} 0 1 0 ${2 * rx},0a${rx},${ry} 0 1 0 ${-2 * rx},0z`;

const toes = [oval(88, 30, 13, 22), oval(114, 34, 12, 20), oval(137, 45, 11, 18), oval(157, 61, 10, 15)].join('');
const bigToe = oval(52, 42, 23, 31);
const sole = 'M28,96C28,76 50,72 75,69C105,65 150,68 166,92C178,112 172,144 164,174C158,199 156,219 158,247C160,287 140,314 108,314C74,314 58,290 58,252C58,217 44,187 36,152C30,127 28,110 28,96z';

export const FOOT = {
  view: '0 0 230 322', outline: [bigToe, toes, sole], clip: sole + bigToe + toes,
  zones: {
    brain: { d: bigToe, at: [52, 45] },
    sinuses: { d: toes, at: [178, 24], from: [147, 41] },
    eyes: { d: box(80, 74, 37, 13, 6), at: [98.5, 83] },
    ears: { d: box(121, 76, 38, 13, 6), at: [140, 85] },
    thyroid: { d: oval(53, 96, 22, 11), at: [53, 98.5] },
    lungs: { d: box(82, 96, 66, 34, 12), at: [115, 115.5] },
    heart: { d: oval(60, 122, 18, 12), at: [60, 124.5] },
    shoulder: { d: box(153, 100, 24, 34, 10), at: [178, 96], from: [165, 112] },
    'solar-plexus': { d: oval(98, 146, 29, 11), at: [98, 148.5] },
    stomach: { d: box(55, 163, 38, 24, 9), at: [74, 177.5] },
    liver: { d: box(98, 163, 58, 24, 9), at: [127, 177.5] },
    kidneys: { d: box(84, 193, 44, 17, 8), at: [106, 204] },
    intestines: { d: box(70, 216, 82, 26, 10), at: [111, 231.5] },
    bladder: { d: box(72, 248, 40, 17, 8), at: [92, 259] },
    sciatic: { d: box(70, 271, 80, 34, 16), at: [110, 290.5] },
    spine: { d: 'M10,110L39,110C42,136 52,170 62,204C66,219 67,238 67,262L40,262L40,200z', at: [18, 214], from: [50, 190] },
  },
};

const finger = (x, y, w, h) => box(x, y, w, h, w / 2 - 0.1);
const fingers = [finger(64, 26, 25, 110), finger(93, 12, 26, 124), finger(123, 22, 25, 114), finger(152, 50, 22, 86)].join('');
const palm = 'M62,128C62,112 78,114 92,116L150,116C168,112 176,118 176,136L174,214C172,254 150,284 116,284C84,284 66,262 62,232z';
const thumb = 'M66,236C48,224 30,190 20,160C14,142 32,132 42,148C52,166 60,176 74,184z';
const tips = [finger(64, 26, 25, 34), finger(93, 12, 26, 34), finger(123, 22, 25, 34), finger(152, 50, 22, 32)].join('');

export const HAND = {
  view: '0 0 230 296', outline: [fingers, thumb, palm], clip: fingers + thumb + palm,
  zones: {
    'h-brain': { d: 'M10,130h42v32l-30,14z', at: [20, 122], from: [28, 146] },
    'h-sinuses': { d: tips, at: [196, 42], from: [166, 62] },
    'h-eyes': { d: box(68, 118, 48, 14, 6), at: [92, 127.5] },
    'h-thyroid': { d: oval(72, 214, 19, 11), at: [30, 236], from: [66, 216] },
    'h-lungs': { d: box(70, 137, 60, 30, 11), at: [100, 154.5] },
    'h-heart': { d: oval(152, 152, 20, 14), at: [152, 154.5] },
    'h-solar-plexus': { d: oval(114, 183, 29, 11), at: [114, 185.5] },
    'h-stomach': { d: box(97, 199, 46, 18, 8), at: [120, 210.5] },
    'h-kidneys': { d: box(99, 222, 42, 17, 8), at: [120, 233] },
    'h-intestines': { d: box(84, 244, 72, 25, 11), at: [120, 259] },
    'h-spine': { d: 'M56,224L74,230C78,250 88,264 100,274L92,292L56,270z', at: [36, 268], from: [76, 256] },
  },
};
