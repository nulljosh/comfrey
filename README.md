<img src="icon.svg" width="80" height="80" alt="Comfrey icon">

![version](https://img.shields.io/badge/version-v3.0.0-0074D9) [![tests](https://github.com/nulljosh/comfrey/actions/workflows/test.yml/badge.svg)](https://github.com/nulljosh/comfrey/actions/workflows/test.yml) [![App Store](https://img.shields.io/badge/App%20Store-iPhone%20%26%20Mac-0074D9?logo=apple&logoColor=white)](https://apps.apple.com/app/id6785764864) ![license](https://img.shields.io/badge/license-Apache%202.0-0074D9)

Small habits for how you look and live, maps of the points to press when something's sore, and a log for your medications. Try it at [comfrey.jaybulb.com](https://comfrey.jaybulb.com). Formerly Machaon, and the App Store apps still have that name.

<p>
<img src="screenshots/web/today.png" width="200" alt="Today">
<img src="screenshots/web/looks.png" width="200" alt="Looksmaxxing">
<img src="screenshots/web/feet.png" width="200" alt="Foot map">
<img src="screenshots/web/more.png" width="200" alt="More">
</p>

## Features
- Looksmaxxing and lifemaxxing: pick up to five habits in each. Every one says how good the evidence is.
- Foot, hand, belly and acupuncture maps. Tap a zone to see how to press it.
- Log a dose in two taps, with an interaction check against what you're already on.
- 200 substances with harm reduction notes, written by hand.
- Biometrics and lab results, with anything out of range flagged.

## Run
```bash
npm install && npm run dev && npm test
```

Native apps: `ios/` and `macos/`, each an xcodegen `project.yml`. Docs: [whitepaper](docs/WHITEPAPER.md), [architecture](docs/ARCHITECTURE.md), [API](docs/API.md), [roadmap](roadmap.md), [brand](brand/BRAND.md).

<img src="docs/architecture.svg" width="600" alt="Architecture">

Apache 2.0, 2026 Joshua Trommel.
