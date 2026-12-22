<img src="icon.svg" width="80" height="80" alt="Machaon icon">

![version](https://img.shields.io/badge/version-v2.4.0-0074D9) [![tests](https://github.com/nulljosh/machaon/actions/workflows/test.yml/badge.svg)](https://github.com/nulljosh/machaon/actions/workflows/test.yml) [![App Store](https://img.shields.io/badge/App%20Store-iPhone-0074D9?logo=apple&logoColor=white)](https://apps.apple.com/app/id6785764864) ![license](https://img.shields.io/badge/license-Apache%202.0-0074D9)

Track what you take, and what it does. Formerly Intake and Healstack. A dose log, a harm reduction library and a health dashboard. Your data is stored on your device, and the web and iPhone apps can sync it to your account.

<p>
<img src="screenshots/ios/home.png" width="200" alt="Home">
<img src="screenshots/ios/library.png" width="200" alt="Library">
<img src="screenshots/ios/insights.png" width="200" alt="Insights">
<img src="screenshots/ios/body.png" width="200" alt="Body">
</p>

## Features
- Log a dose in two taps, with an interaction check against what you're already on.
- 200 substances with harm reduction notes, written by hand.
- Tolerance, check-ins, biometrics and lab results, with anything out of range flagged.
- Bodywork maps and a symptom finder, lab PDF import and CSV export on the web.
- Web, iPhone and Mac apps, with an Apple Watch app in the source. The web app works offline.

## Run
```bash
npm install
npm run dev   # dev server
npm test      # tests
```

Native apps: `ios/`, `ios/watchos/` and `macos/`, each with an xcodegen `project.yml`. Docs: [whitepaper](docs/WHITEPAPER.md), [architecture](docs/ARCHITECTURE.md), [API](docs/API.md), [roadmap](roadmap.md), [brand](brand/BRAND.md).

<img src="architecture.svg" width="600" alt="Architecture">

Apache 2.0, 2026 Joshua Trommel.
