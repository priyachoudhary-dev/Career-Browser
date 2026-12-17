# Deploying Career Browser to Fly.io

This guide walks through deploying the backend to [Fly.io](https://fly.io) so
friends can install the Android APK and use the app without your laptop
running.

What you get at the end:

- A public HTTPS URL like `https://career-browser.fly.dev`
- SQLite + posters living on a persistent volume (survives deploys/restarts)
- A release APK built with that URL baked in

---

## 0. Prerequisites

- A Fly account (you've already created one ✅)
- The Fly CLI installed: <https://fly.io/docs/flyctl/install/>
  - Windows: `iwr https://fly.io/install.ps1 -useb | iex`
- Logged in: `fly auth login`

> Fly's free allowance moved to **$5/month free credit** with a credit card
> required. A small auto-stopping backend like ours typically stays under
> that — first request after idle takes ~3-5s while it spins up.

---

## 1. Pick a unique app name and region

The `app` value in `fly.toml` must be globally unique across Fly. Edit
`backend/fly.toml`:

```toml
app = "career-browser-<your-handle>"   # e.g. career-browser-sandeep
primary_region = "bom"                 # bom=Mumbai, sin=Singapore, fra=Frankfurt
```

---

## 2. Create the app and the persistent volume

From the `backend/` directory:

```powershell
# create the app on Fly (this does NOT deploy yet)
fly launch --no-deploy --copy-config --name career-browser-<your-handle> --region bom

# create a 3 GB persistent volume in the same region (~$0.45/mo)
fly volumes create career_data --size 3 --region bom --yes
```

The volume `career_data` matches the `[mounts].source` in `fly.toml`, and
will be mounted at `/data` inside the container.

---

## 3. Set your secrets

API keys are NOT stored in `fly.toml`. They go into Fly's encrypted secrets
store (injected as env vars at runtime):

```powershell
fly secrets set GEMINI_API_KEY="<paste your Gemini key here>"

# optional — only if you want YouTube videos in the UI
fly secrets set YOUTUBE_API_KEY="<paste your YouTube key here>"

# only if you switch IMAGE_PROVIDER to something other than gemini:
# fly secrets set POLLINATIONS_API_KEY="sk_..."
# fly secrets set CLOUDFLARE_API_TOKEN="..."  CLOUDFLARE_ACCOUNT_ID="..."
```

---

## 4. Deploy

```powershell
fly deploy
```

This builds the Docker image from `Dockerfile`, uploads it, and starts the
machine with the volume mounted at `/data`.

When it's done, verify:

```powershell
fly status            # should show machine "running"
fly logs              # tail logs; look for "backend ready"
fly open              # opens https://<app>.fly.dev/admin
```

The admin UI works the same as locally. CORS is open, so the Flutter app
talks to it directly.

---

## 5. (Optional) Migrate your local data to the Fly volume

If you've already generated professions and posters locally and don't want
to regenerate, copy them to the deployed volume.

```powershell
# from D:\Career Browser\backend
# 1) Stop your local backend so the SQLite WAL is checkpointed cleanly.

# 2) Upload the database
fly ssh sftp shell
#  > put data/career.db /data/career.db
#  > quit

# 3) Upload posters (one shot via tar through ssh):
tar -c -C data posters | fly ssh console -C "tar -x -C /data"

# 4) Restart the machine so the freshly-uploaded DB is picked up:
fly apps restart
```

If `tar` isn't available on Windows, use WSL or `7z a -ttar` to create the
tarball, then pipe it. Easiest alternative: open `fly ssh console`, then in
another shell use `fly ssh sftp shell` and `put` files one by one.

---

## 6. Build the release APK pointing at your Fly URL

Back in the Flutter app folder:

```powershell
cd D:\Career Browser\app

# Replace the URL with whatever `fly open` showed.
flutter build apk --release `
    --dart-define=API_BASE_URL=https://career-browser-<your-handle>.fly.dev

# The APK lands at:
#   build\app\outputs\flutter-apk\app-release.apk
```

> Currently the release build is signed with the debug key (see
> `app/android/app/build.gradle.kts`). That's fine for sideloading to
> friends. If you ever ship to Play Store, generate a proper upload key
> first.

Send `app-release.apk` to friends however you like (Drive, WhatsApp,
Telegram). They'll need to enable "Install unknown apps" once on first
install.

---

## 7. Day-to-day ops

| Action | Command |
|---|---|
| View logs (live) | `fly logs` |
| SSH into the running machine | `fly ssh console` |
| Restart the app | `fly apps restart` |
| Change provider without redeploy | `fly secrets set IMAGE_PROVIDER=cloudflare` |
| Scale always-on (no cold starts) | edit `fly.toml`: `min_machines_running = 1`, then `fly deploy` |
| Check costs so far | `fly orgs show personal` → billing |

---

## Troubleshooting

**`fly deploy` fails with "no such file or directory: data/career.db"**
This shouldn't happen now — `db.js` creates the directory at startup. If
you see it, run `fly ssh console -C "ls -la /data"` to confirm the volume
is mounted.

**App on phone shows "Cannot reach backend"**
- Check Fly URL is HTTPS (Android release builds block cleartext HTTP)
- Verify with: `curl https://<your-app>.fly.dev/api/health`
- If the machine was sleeping, the first request takes ~3-5s. Hit it once
  from a browser, then retry from the phone.

**Posters appear broken on phone but work in browser**
The Flutter app caches images aggressively. After a re-upload, do a "Clear
data" on the app once.

**Image generation fails with 429 / quota errors**
Same as local — your Gemini credits are out. Either top up or switch
provider via `fly secrets set IMAGE_PROVIDER=cloudflare` (after setting the
Cloudflare token + account ID secrets).
