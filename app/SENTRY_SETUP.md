# Sentry crash reporting setup

The app already ships with `sentry_flutter` wired into `lib/main.dart` — it
just needs a DSN before it actually phones home. Without a DSN, Sentry stays
silent and the rest of the app keeps working normally.

## One-time setup (5 minutes)

1. **Create a free account** at <https://sentry.io>. The free tier is fine for
   launch (see limits below).
2. In the Sentry dashboard, click **Create Project**, pick **Flutter**, and
   name it `career-browser`. Pick whichever team / org you set up at signup.
3. Sentry shows you a code snippet that contains a line like:

   ```dart
   options.dsn = 'https://abcdef0123456789@o123456.ingest.sentry.io/7890123';
   ```

   **Copy just the URL** (the `https://…@…sentry.io/…` part). That's the DSN.
4. Open `app/.env` in this repo and add a line:

   ```env
   SENTRY_DSN=https://abcdef0123456789@o123456.ingest.sentry.io/7890123
   ```

   (Paste your actual DSN, not the placeholder above.)
5. Rebuild the APK:

   ```powershell
   cd "D:\Career Browser\app"
   flutter clean
   flutter build apk --release --split-per-abi
   ```

   Reinstall on the device / emulator. That's it — crash reporting is live.

## Verifying it works

In the Sentry project, open **Issues**. To force a test event, you can briefly
add `throw Exception('sentry smoke test');` anywhere in `main.dart`, run the
app, then revert. The event should land in the Sentry dashboard within a few
seconds.

## Free-tier limits (as of 2026)

- **5,000 errors / month** — plenty for early launch.
- **30 days of event retention** — old issues age out unless you upgrade.
- **1 user** on the team — fine for solo dev.
- **10,000 performance units / month** — we don't use perf monitoring yet, so
  this doesn't bite.

If you blow past the cap you'll just stop ingesting new events until the next
month rolls over (or you upgrade). The app keeps working — Sentry failures
never propagate to the user.

## Rotating / disabling

- To **rotate** the DSN: in Sentry → **Settings → Projects → career-browser →
  Client Keys (DSN)**. Delete the old key, paste the new one into `app/.env`,
  rebuild.
- To **disable** Sentry temporarily, just remove the `SENTRY_DSN` line from
  `app/.env` and rebuild. `lib/main.dart` no-ops when the DSN is empty.
