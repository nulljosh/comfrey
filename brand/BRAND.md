# Comfrey brand kit

Comfrey is a wild plant people wrapped around sprains. They called it knitbone. The app was called Machaon until 3.0, and the iPhone, Watch and Mac apps still are.

- **Icon**: a flower whose two petals make a heart, in comfrey's blue and pink, on a comfrey stem. `icon-tile.svg` is square, `../icon.svg` has round corners. No text. `mark.svg` is the flower in `currentColor`.
- **Colour**: accent `#0074D9`, buttons `#0066c0`, leaf `#2f9e58`, petal `#ff5c93`. White and cool greys behind. Never brown, beige, purple or teal.
- **Type**: Comfrey Sans, which is Inter renamed, with a leaf for a full stop. Letters and figures are proportional. Regular, Medium, Semibold, Bold. SIL Open Font License, in `../fonts/OFL.txt`.
- **Space**: 8 point grid. Cards 28, controls fully round, 44 points or taller.
- **Voice**: plain and kind. No face ratings, no streaks, no cures.

Rebuild: `scripts/gen_font.py` (`--check` tests it), `scripts/gen_brand.py`, then `scripts/gen_png.py`. All output is committed.
The iPhone and Mac icon (`../ios/Healstack.icon`) still has the old stethoscope. It changes with those apps.
