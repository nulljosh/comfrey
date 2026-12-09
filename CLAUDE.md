# Machaon

Renamed from Dose 2026-07-01 to Healstack, then Intake (2026-10-04), then Machaon (2026-10-21, because the App Store name Intake belongs to another developer). GitHub repo is nulljosh/machaon, domain machaon.jaybulb.com. Bundle IDs, App Group, and URL scheme (dose://) intentionally left as `dose` to avoid re-provisioning/App Store relinking.

Machaon everywhere: app, store listing, web, machaon.jaybulb.com, repo, font. Old names kept on purpose: Pages project `healstack`, bundle id and App Group `dose`, URL schemes, the `Healstack` Xcode project and scheme, all storage keys. intake.jaybulb.com keeps serving.

## Rules
- System font (SF Pro, Helvetica elsewhere), no custom face, clrs.cc blue `#0074D9`, flat, no shadows or gradients. Brand kit: `brand/BRAND.md`
- Mobile-first, bottom nav, safe-area-inset support
- Supabase auth: login, register, password reset (PASSWORD_RECOVERY event flow)
- Interaction checker must warn when logging substance that interacts with active stack
- No emojis

## The loop

Current handoff: `docs/LOOP-HANDOFF.md`. QA the landing and app until spotless.

## Run
```bash
npm run dev       # Dev server
npm test          # Run tests
npm run build     # Production build
./deploy.sh       # Deploy to Cloudflare Pages (direct-upload)
```

## Deploy
Migrated from Vercel to Cloudflare Pages 2026-08-06. Direct-upload via `wrangler pages deploy` (not git-connected, to avoid staleness). Serverless functions ported to Cloudflare Pages Functions (`functions/api/stripe.js`, `functions/api/stripe-webhook.js`, `functions/api/sync.js`). KV namespace binding for sync data (`DOSE_KV`, id `933180aeff6b45e58e39b258b2fbe25b`). Secrets managed via `wrangler pages secret put`; run locally via `wrangler pages dev dist`. Custom domain must be explicitly attached via Pages API (`POST .../pages/projects/healstack/domains`), a DNS CNAME alone is not enough, causes 522 until the domain is registered on the Pages project itself. `DOSE_SYNC_TOKEN` secret set fresh 2026-08-06 (Cloudflare KV was empty pre-migration, Vercel used a separate `@vercel/kv` store, no data migration needed); real app users need this token in their browser's `dose:sync_token` localStorage key. Cloudflare secret updates take ~1-2 min to propagate across all edge PoPs, expect transient 401s on `/api/sync` right after a `wrangler pages secret put`, not a bug.

## Key Files
- src/App.jsx: App shell with routing, OS-aware theme (auto dark/light + manual toggle), nav.
- src/main.jsx: React entry point.
- src/pages/Dashboard.jsx: Active stack and recent dose entries.
- src/components/InteractionChecker.jsx: Interaction checker logic and UI.
- src/data/substances.js: Substance dataset with harm reduction notes and interactions.
- src/index.css: Full design system (portfolio vibe tokens).
- src/design-tokens.css: Token reference (vibed from heyitsmejosh.com).

## iOS
- ios/: SwiftUI iOS app. xcodegen (project.yml). iOS 17+.
- xcodegen generate && xcodebuild build -scheme Healstack -project Healstack.xcodeproj -destination "platform=iOS Simulator,name=iPhone 17 Pro"

## Pending
- `.env.local` (`VITE_SUPABASE_*`, `HEALSTACK_EMAIL`/`HEALSTACK_PASSWORD`) is gitignored and keeps going missing; recreate it before running locally.
- Account recovery: the real account is on Joshua's Gmail, not iCloud. Reset the password there rather than chasing the iCloud reset email.
- Stripe secrets (`STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, real `STRIPE_PRICE_ID`) are deliberately unset on Cloudflare (the app is free; the $1 CSV-export gate isn't load-bearing). The functions are deployed and return 400 on missing config, so Pro unlock won't work until they're set.

## project.yml generates files, never edit the generated file

Where a `project.yml` declares an `entitlements:` or `info:` block with `properties:`,
xcodegen **regenerates** that file on every `xcodegen generate`. Editing
`Info.plist` or `*.entitlements` directly there is silently reverted on the next
generate, the build still succeeds, so nothing tells you. This is the mechanism
behind Sign in with Apple repeatedly "disappearing". Put the key in `project.yml`,
then verify against the built artifact, not the source:
`codesign -d --entitlements - <app>` and the app's `Contents/Info.plist`.

Also: a duplicate `entitlements:` key in one target silently drops the first block's
keys (last wins in YAML).

## Ingested 2026-10-21
- [ ] [P1] Stale App Store description. It still says Healstack, not Machaon. (notes/attachments/2026-10-21/machaeon-2.png)
- [ ] [P1] App Store screenshots show the "What's New in v2.3.2" modal. Retake without it. (notes/attachments/2026-10-21/machaeon-1.png)
- [ ] [P2] Splash screen should show the new logo, animate as it loads, and show the onboarding process to new users.

## Stashed 2026-11-07
- [ ] Next App Store version: the Mac 2.3.5 and iPhone 2.4.0 support and marketing URLs still point at heyitsmejosh.com and healstack.heyitsmejosh.com (lapsed, dead; App Review can reject on it). Set both to https://machaon.jaybulb.com in the new version's localizations. Live versions cannot be edited.
