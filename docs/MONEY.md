# Machaon Money

How Machaon makes money. The company plan is `REVENUE.md` in the Code root; the ledger is `GTM.md`.

## Price and rail

Free to download and use. Machaon Pro is $1.99 a month or $14.99 a year (US dollars) with a 3-day free trial: Stripe on the web, the App Store in the apps. One purchase works in both. Accounts and installs from before Pro keep everything.

## What is actually sold

Patterns: when you log, what you take most, how doses line up with sleep and heart rate, and a chart for every lab marker. Logging, the interaction checker, tolerance, reminders, flagged results and the CSV export are free and stay free: safety and your own data are never sold back to you.

## Who pays and why

A person who logs every day and wants to see what the log is telling them. Tracking is free so the habit forms.

## Cost to serve

No paid AI. Stripe takes its fee per sale and nothing else is billed per use. Sync data sits in Cloudflare KV on Pages. Accounts run on Supabase (the shared spark project), which the code does not cap.

## Where we are

- 2026-06-28: Terms checkbox and GitHub sign-in added (repo notes).
- 2026-08-06: Stripe secrets were deliberately left unset on Cloudflare, so the $1 unlock does not work until they are set. Not rechecked since.
- 2026-09-20: both store builds sat in the 4.3(a) wave.
- 2026-10-21: renamed to Machaon, because the store name Intake belongs to another developer.
- 2026-12-18: the $1 export unlock (never switched on) was replaced by Machaon Pro.
- Revenue: no verified number (the App Store Connect key cannot read sales yet).

## Role in the company plan

Catalogue. Free with Pro, the same as the other apps; under Stage 2 it earns its place or is retired.

## Next

Test one payment from start to finish in Stripe test mode, then submit iOS 2.5.0 and Mac 2.4.0 with the two plans.

## Million, billion, trillion

**A million.** Machaon is the habit log people keep for years.

**A billion.** Machaon is the harm reduction log on every Jaybulb device, with the export free for anyone who asks for it.

**A trillion.** Machaon is a personal health record people own and carry, with the export as the standard and nobody selling it.

## Change it

Web: the `STRIPE_PRICE_ID` secret on the Cloudflare Pages project, then redeploy. Store, if the app ever goes paid: `asc pricing schedule create --app 6785764864 --price 0.99 --base-territory USA --start-date YYYY-MM-DD`. Only with Joshua's yes in chat.

Anyone who got Machaon while it was free keeps it free.

*ASC 6785764864. Verified 2026-11-02.*
