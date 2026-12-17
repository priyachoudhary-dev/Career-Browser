# Career Browser — Project HANDOFF

**What this is:** This is the complete handoff document for **Career Browser** by **Cinute InfoMedia** — a Tinder-style career-discovery mobile app for Indian students aged 12-20. The codebase is finished and fully pushed to GitHub; what remains is *shipping it*: deploying the backend to AWS over HTTPS, and publishing the Flutter app to the Google Play Store and the Apple App Store. This file carries everything a fresh session needs end to end — architecture, local setup, deploy playbooks, store submission steps, secrets handling, and conventions — so work can continue without re-discovery and without conflicts.

## HOW TO USE THIS (for the next session)

- **Read this entire file first** before writing code, running a deploy, or touching git. It is the single source of truth.
- **The repo is already created, pushed, and fully synced** — `main` @ `2fb2d61` (run `git log --oneline` for the current tip), clean working tree, local == `origin/main`. You do not need to re-create or re-push anything; you build on top of it.
- **Your mission, in order:**
  1. **Deploy the backend to AWS** — public HTTPS URL; SQLite DB + posters must persist across restarts/deploys. (Currently configured only for Fly.io; AWS is the new target.)
  2. **Publish the Flutter app to the Google Play Store** (Android).
  3. **Publish the Flutter app to the Apple App Store** (iOS — needs a Mac).
- **Keep the current "Playful Discovery" design** (neutral canvas + violet `#7C5CFF`). The user confirmed it stays — do not redesign.
- **Hard rules throughout:** never commit secrets (`.env`, `*.jks`, `key.properties`, `career.db`); keep the Gemini key server-side only; work on feature branches and open PRs; **never force-push `main`**.

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Architecture & Repo Layout](#2-architecture--repo-layout)
3. [Current State (done / pending)](#3-current-state-done--pending)
4. [Local Setup & Run](#4-local-setup--run-windows--powershell)
5. [Design Note — keep "Playful Discovery"](#5-design-note--keep-playful-discovery)
6. [Deploy Backend to AWS](#6-deploy-backend-to-aws)
7. [Wire the AWS URL into the App](#7-wire-the-aws-url-into-the-app)
8. [Publish to Google Play Store (Android)](#8-publish-to-google-play-store-android)
9. [Publish to Apple App Store (iOS)](#9-publish-to-apple-app-store-ios)
10. [Security, Secrets & Inventory](#10-security-secrets--inventory)
11. [Conventions & Known Issues](#11-conventions--known-issues)
12. [Prioritized Roadmap Checklist](#12-prioritized-roadmap-checklist)
13. [Quick Reference](#13-quick-reference)

---

## 1. Project Overview

**Career Browser** (by **Cinute InfoMedia**) is a Tinder-style career-discovery mobile app for **Indian students aged 12-20**. It turns career exploration into a swipe experience.

**What it does**

- **Swipe deck** — users swipe through **~375 curated professions**. Each card is a full-bleed AI-generated poster image + profession title + category. Tap a card to **flip** it → "what we do" + key responsibilities → **Explore** opens a full detail page.
- **11 science-backed assessments** — short self-discovery quizzes.
- **AI profile** — an AI-written "Your story so far" narrative built from the user's activity.
- **"My interests"** — free-text input → AI matches the user to fitting careers.
- **Saved careers** — bookmark professions to revisit.
- **Gamification** — badges + a daily streak.
- **Legal/privacy screens** — already built in-app.

The profession text and poster images are produced by an **AI content pipeline** in the backend (Gemini for text, a selectable image provider for posters) and served to the app over a REST API.

---

## 2. Architecture & Repo Layout

### High-level architecture

```
┌─────────────────────────┐        HTTPS (prod) / HTTP (dev)        ┌──────────────────────────────┐
│  Flutter app (app/)      │  ───────────────────────────────────▶  │  Node + Express API (backend/) │
│  Android • Web           │     GET /api/professions               │  src/server.js  (PORT 3001)    │
│  (iOS icons configured,  │     GET /api/health                    │                                │
│   no ios/ project yet)   │     poster image URLs                  │  ├─ SQLite (node:sqlite)       │
│                          │  ◀───────────────────────────────────  │  │   data/career.db            │
│  Reads API_BASE_URL via  │     JSON + PNG posters                  │  ├─ /admin  (HTML admin UI)    │
│  --dart-define / .env     │                                        │  └─ Autopilot AI pipeline:     │
└─────────────────────────┘                                         │      Gemini 2.5 Flash (text) + │
                                                                     │      image provider (posters) │
                                                                     └──────────────────────────────┘
```

- The **app is a pure client**: it only calls the backend's public REST API (`/api/professions`, `/api/health`) and loads poster images by URL. No secrets live in the app.
- The **backend** owns all data and AI generation: Express serves the API + `/admin` UI, SQLite stores professions, and the **Autopilot pipeline** auto-discovers professions, writes their text with **Gemini 2.5 Flash**, and generates poster images via a selectable provider (`cloudflare` | `gemini` | `pollinations` | `none`).

### Repo layout

```
Career-Browser/
├── app/                    # Flutter app (Android + Web; iOS icons/splash configured, no ios/ folder yet)
│   ├── lib/                #   Dart source
│   │   └── theme/          #   theme_config.dart + app_theme.dart ("Playful Discovery")
│   ├── android/            #   android/app/build.gradle.kts holds signing config
│   ├── web/
│   ├── assets/
│   ├── flutter_launcher_icons.yaml   # ios:true (icon flattened on white, alpha removed)
│   ├── flutter_native_splash.yaml    # ios:true
│   ├── pubspec.yaml        #   name=career_browser, version=0.2.0+1
│   ├── .env / .env.example #   API_BASE_URL (dev)
│   ├── README.md
│   └── SENTRY_SETUP.md
├── backend/                # Node.js + Express + SQLite + AI content pipeline
│   ├── src/server.js       #   entrypoint (npm start → node src/server.js, PORT=3001)
│   ├── scripts/
│   ├── data/
│   │   ├── career.db       #   GITIGNORED — NOT in repo (plus career.db-wal/shm)
│   │   └── posters/        #   178 PNGs, ~292 MB — COMMITTED in repo
│   ├── Dockerfile          #   node:22-alpine, npm ci --omit=dev, EXPOSE 3001
│   ├── fly.toml            #   OLD deploy config (Fly.io) — being replaced by AWS
│   ├── .env / .env.example #   GEMINI_API_KEY etc. (.env gitignored)
│   ├── DEPLOY.md           #   Fly.io deploy guide (reference only now)
│   ├── README.md
│   └── package.json
├── README.md
└── TRANSFER_SETUP.md
```

### Repo coordinates

- **GitHub:** https://github.com/priyachoudhary-dev/Career-Browser (**public**)
- **Branch:** `main`. **HEAD = `2fb2d61`** (3 commits — `feb9d9b` was the last *code* commit; `2fb2d61` adds this HANDOFF.md; run `git log --oneline` for the tip). Working tree clean; local `main` == `origin/main` (fully synced).
- **git identity (this machine):** `Priya Choudhary <choudharypriya719@gmail.com>`
- **`gh` CLI:** authenticated as `priyachoudhary-dev` (repo scope).
- **Local path (this machine):** `D:\Code\Learning\Tinder\Career-Browser-portable` (Windows 11, PowerShell).

---

## 3. Current State (done / pending)

### Done

- **Repo created, pushed, and fully synced** — `main` @ `2fb2d61` (run `git log --oneline` for the current tip), clean working tree, local == `origin/main`.
- **Flutter app functional** on Android + Web — swipe deck, flip cards, detail pages, 11 assessments, AI profile, "My interests" → AI match, saved careers (bookmarks), badges, daily streak, legal/privacy screens.
- **Both themes implemented and working** — light ("Playful Discovery": neutral canvas + violet accent `#7C5CFF`) and dark (`_darkColors()`), selectable via in-app **Appearance** screen (Light / Dark / Follow system).
- **Backend complete** — Express API, SQLite via `node:sqlite` (no native deps), `/admin` UI, Autopilot AI pipeline (text + images).
- **178 poster PNGs committed** (~292 MB) in `backend/data/posters/`.
- **Production-ready Dockerfile** (`backend/Dockerfile`, `node:22-alpine`).
- **iOS icons/splash configured** — `flutter_launcher_icons.yaml` and `flutter_native_splash.yaml` have `ios:true` (icon flattened on white, alpha removed).

### Pending (what the next session must drive)

1. **Deploy backend to AWS** — HTTPS public URL; SQLite DB + posters must persist across restarts/deploys. (Currently configured only for Fly.io.)
2. **Publish to Google Play Store** (Android).
3. **Publish to Apple App Store** (iOS).
4. **Back up the existing Android upload keystore** — a Cinute keystore (alias `careerbrowser`, created 14 Jun 2026) now sits in `app/android/` on the Mac (gitignored, not in repo; details in §8). Back it up to a company vault and confirm whether it is already registered in Play Console. Without `key.properties`, release builds silently fall back to the **debug** key.
5. **Generate the iOS project** — no `app/ios/` Runner project exists yet; needs `flutter create --platforms=ios .` + a **Mac + Xcode**.
6. **Rotate the Gemini API key** before go-live — the dev key was pasted in chat earlier. Rotate at https://aistudio.google.com/apikey. The Gemini key must stay **server-side only** — never ship it in the Flutter app (it would be extractable).

### Known stale copy (non-blocking)

- The Appearance screen's **"Light"** option subtitle still reads **"Bright magenta theme"** — leftover text. The actual light theme is neutral + violet (`#7C5CFF`). Update the subtitle copy when convenient. This is a **label fix only, not a redesign** — the current design stays.

---

## 4. Local Setup & Run (Windows / PowerShell)

### Prerequisites

- **Flutter 3.41+ / Dart 3.11+** (pubspec requires SDK `^3.11.1`) — https://docs.flutter.dev/get-started/install/windows
- **Node 20+** (production image uses `node:22-alpine`)
- **Git** + **gh CLI** (optional, for PRs)
- For Android builds: **Android Studio** + Android SDK. For iOS builds: a **Mac with Xcode** (cannot be done on Windows).

### Clone

```powershell
cd D:\Code\Learning\Tinder
git clone https://github.com/priyachoudhary-dev/Career-Browser.git
cd Career-Browser
```

> The existing local copy on this machine is at `D:\Code\Learning\Tinder\Career-Browser-portable`.

### 4a. Backend

```powershell
cd D:\Code\Learning\Tinder\Career-Browser\backend

# 1. Install dependencies
npm install

# 2. Create the env file from the template, then fill in keys
Copy-Item .env.example .env
notepad .env
```

Fill in `backend\.env` (template `backend\.env.example`). Env vars:

| Variable | Purpose | Notes / default |
|---|---|---|
| `GEMINI_API_KEY` | **Required** — AI text generation | Rotate before prod |
| `GEMINI_MODEL` | Text model | `gemini-2.5-flash` |
| `GEMINI_IMAGE_MODEL` | Gemini image model | `gemini-2.5-flash-image` |
| `IMAGE_PROVIDER` | Poster provider | `cloudflare` (default) \| `gemini` \| `pollinations` \| `none` |
| `CLOUDFLARE_API_TOKEN` | Workers AI (if `IMAGE_PROVIDER=cloudflare`) | |
| `CLOUDFLARE_ACCOUNT_ID` | Workers AI | |
| `CLOUDFLARE_IMAGE_MODEL` | CF image model | `@cf/black-forest-labs/flux-1-schnell` |
| `POLLINATIONS_MODEL` | (if `IMAGE_PROVIDER=pollinations`) | `flux` |
| `YOUTUBE_API_KEY` | Optional — video search | Skipped if blank |
| `PORT` | API port | `3001` |
| `HOST` | Bind host | `127.0.0.1` (dev) |
| `DB_PATH` | SQLite file path | `./data/career.db` |
| `POSTERS_DIR` | Poster directory | points at `backend/data/posters` |
| `ADMIN_USER` / `ADMIN_PASS` | `/admin` login (HTTP Basic) | Blank = open in dev; **required in production** or `/admin` returns 503 |
| `TRUST_PROXY` | Trust `X-Forwarded-For` | Blank in dev; `1` behind Caddy/ALB |
| `AI_RATE_LIMIT_PER_MINUTE` | Per-IP cap on `/api/interests` + `/api/narrative` | `10` |

```powershell
# 3. Run the backend
npm start            # → node src/server.js, listens on http://127.0.0.1:3001
```

Then open:
- Public API health: http://127.0.0.1:3001/api/health
- Professions: http://127.0.0.1:3001/api/professions
- Admin UI (pipeline control): http://127.0.0.1:3001/admin

> **Important — the database is NOT in the repo.** `data/career.db` (and `career.db-wal` / `career.db-shm`) are gitignored. A fresh clone starts with **no professions data**. You must either (a) run the **Autopilot pipeline from `/admin`** to generate professions text + images into a new `career.db`, or (b) copy/migrate an existing `career.db` from a machine that already has one. The **178 poster PNGs are in the repo** (`backend/data/posters/`), so only the DB needs seeding/migration.

### 4b. Flutter app

```powershell
cd D:\Code\Learning\Tinder\Career-Browser\app

# 1. Fetch Dart/Flutter packages
flutter pub get

# 2. Dev config — API base URL
Copy-Item .env.example .env
# Edit app\.env and set API_BASE_URL.
#   - Android emulator  -> http://10.0.2.2:3001   (10.0.2.2 = host's localhost from the emulator)
#   - Web / desktop dev -> http://127.0.0.1:3001
```

Run in development (reads `API_BASE_URL` from `app/.env`):

```powershell
flutter run                           # pick a device/emulator when prompted
flutter run -d chrome                 # run on web
```

Build release (API base URL is injected at build time via `--dart-define`, NOT from `.env`):

```powershell
# Android (uses the HTTPS AWS URL once backend is deployed; release blocks cleartext HTTP)
flutter build apk    --release --dart-define=API_BASE_URL=https://<your-aws-backend-domain>
flutter build appbundle --release --dart-define=API_BASE_URL=https://<your-aws-backend-domain>

# Web
flutter build web    --release --dart-define=API_BASE_URL=https://<your-aws-backend-domain>
```

> **Gotcha:** Android **release** builds block cleartext HTTP, so `API_BASE_URL` for any shipped build **must be HTTPS**. Plain `http://` only works for local dev (emulator `10.0.2.2`).

---

## 5. Design Note — keep "Playful Discovery"

The implemented, confirmed design is **"Playful Discovery"**: a **neutral canvas + violet accent (`#7C5CFF`)**, chosen so the AI poster art stays the hero of each card. **The user has confirmed they want to keep this current design — do not redesign.**

- **Server-driven theming was intentionally DISABLED.** The theme is code-controlled:
  - `app/lib/theme/theme_config.dart` — the bundled "Playful Discovery" palette.
  - `app/lib/theme/app_theme.dart` — builds both light and dark `ThemeData`; `_darkColors()` holds the dark palette.
- Both light and dark themes are fully implemented and working; the in-app **Appearance** screen offers Light / Dark / Follow system.
- **History / do not get confused:** earlier **"Lit Room"** and **"Prism"** redesign concepts were **HTML preview mockups only** (produced in a different session). They are **NOT in the code** and should not be reintroduced. The code's design is "Playful Discovery".
- Minor cleanup (see §11): the Appearance "Light" subtitle still says "Bright magenta theme" (stale); the real light theme is neutral + violet.

---

## 6. Deploy Backend to AWS

> Goal: replace the Fly.io deployment with AWS, serving the Dockerized Node/Express backend (`backend/`) over **HTTPS** (mandatory — Android release builds block cleartext HTTP), with the SQLite DB and the ~292 MB posters on **persistent** storage that survives restarts and redeploys.
>
> Before touching AWS: rotate the leaked dev `GEMINI_API_KEY` at <https://aistudio.google.com/apikey>. The new key goes only into AWS secrets/env — never into git, the Docker image, or the Flutter app.

### Deployment paths, ranked by effort

| # | Option | Persistence | Effort | Rough cost/mo | When to pick |
|---|--------|-------------|--------|---------------|--------------|
| **A** | **Single EC2 (t4g.small ARM) + Docker + EBS at `/data` + Caddy auto-HTTPS** | EBS volume (block storage, survives restarts/redeploys) | **Lowest** | **~$15–20** | **Recommended now.** Closest 1:1 to the current Fly.io single-machine + volume setup. |
| B | ECS Fargate + EFS mounted at `/data` + ALB + ACM TLS | EFS (NFS, survives everything) | Medium–high | ~$45–70 | You want no server to patch and managed scaling, and accept more moving parts. |
| C | Refactor to stateless API: posters → S3+CloudFront, DB → RDS/managed | Fully managed | High (code changes) | Scales with usage | Longer term, once traffic grows. Not needed for launch. |

**Recommendation: Option A.** It's a lift-and-shift of the existing container with the smallest surface area, gives real persistence via one EBS volume (the direct analogue of the Fly.io `career_data` volume mounted at `/data`), and gets free automatic HTTPS from Caddy. Do A to launch; keep B/C as scale-up paths.

---

### Option A — Single EC2 + Docker + EBS + Caddy (RECOMMENDED)

**Architecture:** one ARM EC2 instance running two containers via Docker Compose — the backend (port `3001`, internal only) and Caddy (ports 80/443, terminates TLS and reverse-proxies to the backend). An EBS data volume is mounted on the host at `/data` and bind-mounted into the backend container at `/data`, so `career.db` and `posters/` persist independently of the container and the root disk.

#### A1. Prerequisites (one-time, local Windows / PowerShell)

```powershell
# AWS CLI v2 + a profile with EC2/ECR/SSM rights
aws --version
aws configure            # or: aws configure sso
$env:AWS_REGION = "ap-south-1"   # Mumbai — closest to Indian students; matches Fly 'sin' intent
```

You also need a **domain** you control (e.g. `api.careerbrowser.app`). Caddy needs a real DNS name to issue a Let's Encrypt certificate; a bare EC2 public IP cannot get a trusted TLS cert.

#### A2. Build the image for ARM and push to ECR

The Dockerfile is `node:22-alpine`, `npm ci --omit=dev`, `EXPOSE 3001`, `CMD ["node","src/server.js"]` — no changes needed. Build `linux/arm64` because the instance is Graviton (t4g).

```powershell
# From repo root on the Windows dev box
$ACCOUNT = (aws sts get-caller-identity --query Account --output text)
$REGION  = "ap-south-1"
$REPO    = "career-browser-backend"
$REG     = "$ACCOUNT.dkr.ecr.$REGION.amazonaws.com"

aws ecr create-repository --repository-name $REPO --region $REGION   # once

aws ecr get-login-password --region $REGION | `
  docker login --username AWS --password-stdin $REG

# buildx for cross-arch ARM64 build from the x86 dev machine
docker buildx create --use --name cb 2>$null
docker buildx build --platform linux/arm64 `
  -t "$REG/${REPO}:latest" `
  --push .\backend
```

#### A3. Launch the EC2 instance + EBS data volume

- AMI: **Amazon Linux 2023 (arm64)**. Type: **t4g.small** (2 GB RAM — comfortable headroom over the 512 MB Fly VM).
- **Security group** (tighten — do not leave 3001 open to the world; it's only reached via Caddy on the host):
  - inbound **443/tcp** from `0.0.0.0/0` (HTTPS)
  - inbound **80/tcp** from `0.0.0.0/0` (Let's Encrypt HTTP-01 challenge + redirect to HTTPS)
  - inbound **22/tcp** from **your IP only** (or skip SSH entirely and use **SSM Session Manager**, preferred)
  - do **not** expose **3001**
- Attach an IAM instance role with `AmazonSSMManagedInstanceCore` (for Session Manager) and ECR pull + SSM Parameter Store read (policy in A5).
- Create a **separate EBS volume** (gp3, e.g. **20 GB** — posters are ~292 MB, leaves room for DB growth and image generation) and attach it. Keeping data on its own volume means you can terminate/replace the instance without losing data.

Point your domain's DNS **A record** (e.g. `api.careerbrowser.app`) at the instance's Elastic IP. Allocate an **Elastic IP** and associate it so the address is stable across reboots. (Route 53: create a hosted zone for the domain, add the A record to the EIP. If DNS is elsewhere, add the A record there.)

#### A4. Mount the EBS volume at `/data` (on the server, bash via SSM)

```bash
# Connect: AWS Console → EC2 → Connect → Session Manager  (no SSH key needed)
lsblk                                   # find the data disk, e.g. /dev/nvme1n1
sudo mkfs -t xfs /dev/nvme1n1           # FIRST TIME ONLY — formats; skip if reusing a volume
sudo mkdir -p /data
UUID=$(sudo blkid -s UUID -o value /dev/nvme1n1)
echo "UUID=$UUID /data xfs defaults,nofail 0 2" | sudo tee -a /etc/fstab
sudo mount -a
df -h /data                             # confirm mounted
sudo mkdir -p /data/posters
```

Install Docker + Compose:

```bash
sudo dnf install -y docker
sudo systemctl enable --now docker
sudo usermod -aG docker ssm-user
DOCKER_CONFIG=${DOCKER_CONFIG:-/usr/local/lib/docker}
sudo mkdir -p $DOCKER_CONFIG/cli-plugins
sudo curl -SL https://github.com/docker/compose/releases/latest/download/docker-compose-linux-aarch64 \
  -o $DOCKER_CONFIG/cli-plugins/docker-compose
sudo chmod +x $DOCKER_CONFIG/cli-plugins/docker-compose
```

#### A5. Secrets and env (SSM Parameter Store — never in git or the image)

Store secrets as encrypted SSM parameters (free tier covers standard params). From the Windows dev box:

```powershell
aws ssm put-parameter --name /career-browser/GEMINI_API_KEY --type SecureString --value "THE_ROTATED_KEY"
aws ssm put-parameter --name /career-browser/CLOUDFLARE_API_TOKEN --type SecureString --value "..."
aws ssm put-parameter --name /career-browser/CLOUDFLARE_ACCOUNT_ID --type SecureString --value "..."
# Admin login for /admin — REQUIRED in production (see note below)
aws ssm put-parameter --name /career-browser/ADMIN_USER --type SecureString --value "..."
aws ssm put-parameter --name /career-browser/ADMIN_PASS --type SecureString --value "<long random password>"
# YOUTUBE_API_KEY optional
```

Attach this IAM policy to the instance role (ECR pull + read these params):

```json
{
  "Version": "2012-10-17",
  "Statement": [
    { "Effect": "Allow",
      "Action": ["ecr:GetAuthorizationToken","ecr:BatchGetImage","ecr:GetDownloadUrlForLayer","ecr:BatchCheckLayerAvailability"],
      "Resource": "*" },
    { "Effect": "Allow",
      "Action": ["ssm:GetParameter","ssm:GetParameters","ssm:GetParametersByPath"],
      "Resource": "arn:aws:ssm:ap-south-1:*:parameter/career-browser/*" }
  ]
}
```

On the server, materialize the secrets into a root-only `/data/backend.env`. The **non-secret** vars (`PORT`, `HOST`, `DB_PATH`, `POSTERS_DIR`, model names, `IMAGE_PROVIDER`, `NODE_ENV`) come from the Dockerfile/compose; only secrets live here:

```bash
sudo bash -c 'umask 077; {
  echo "GEMINI_API_KEY=$(aws ssm get-parameter --name /career-browser/GEMINI_API_KEY --with-decryption --query Parameter.Value --output text)"
  echo "CLOUDFLARE_API_TOKEN=$(aws ssm get-parameter --name /career-browser/CLOUDFLARE_API_TOKEN --with-decryption --query Parameter.Value --output text)"
  echo "CLOUDFLARE_ACCOUNT_ID=$(aws ssm get-parameter --name /career-browser/CLOUDFLARE_ACCOUNT_ID --with-decryption --query Parameter.Value --output text)"
  echo "ADMIN_USER=$(aws ssm get-parameter --name /career-browser/ADMIN_USER --with-decryption --query Parameter.Value --output text)"
  echo "ADMIN_PASS=$(aws ssm get-parameter --name /career-browser/ADMIN_PASS --with-decryption --query Parameter.Value --output text)"
} > /data/backend.env'
```

> **Admin login is mandatory in production.** `/admin` uses HTTP Basic auth from `ADMIN_USER` + `ADMIN_PASS`. With `NODE_ENV=production` (the Dockerfile sets it) and either value missing, the backend **locks `/admin` and returns 503** rather than leaving catalogue CRUD and the paid AI pipeline open to the internet. Locally (no `NODE_ENV=production`) it stays open for development.

#### A6. Compose file + Caddyfile (on the server)

`/data/docker-compose.yml` (fill in your account/region and domain):

```yaml
services:
  backend:
    image: ACCOUNT.dkr.ecr.ap-south-1.amazonaws.com/career-browser-backend:latest
    restart: always
    env_file: /data/backend.env
    environment:
      NODE_ENV: production
      HOST: 0.0.0.0
      PORT: "3001"
      DB_PATH: /data/career.db
      POSTERS_DIR: /data/posters
      GEMINI_MODEL: gemini-2.5-flash
      GEMINI_IMAGE_MODEL: gemini-2.5-flash-image
      IMAGE_PROVIDER: cloudflare
      TRUST_PROXY: "1"            # Caddy sits in front: use X-Forwarded-For for the real client IP
      AI_RATE_LIMIT_PER_MINUTE: "10"   # per-IP cap on /api/interests + /api/narrative (Gemini calls)
    volumes:
      - /data:/data           # DB + posters persist here on the EBS volume
    expose:
      - "3001"                # internal only; NOT published to the host

  caddy:
    image: caddy:2-alpine
    restart: always
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - /data/Caddyfile:/etc/caddy/Caddyfile:ro
      - caddy_data:/data      # Caddy's own cert store (named volume)
      - caddy_config:/config
    depends_on:
      - backend

volumes:
  caddy_data:
  caddy_config:
```

`/data/Caddyfile` — Caddy auto-provisions and renews a Let's Encrypt cert for the domain and reverse-proxies to the backend. This is what enforces HTTPS:

```
api.careerbrowser.app {
    reverse_proxy backend:3001
}
```

Bring it up:

```bash
cd /data
aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin ACCOUNT.dkr.ecr.ap-south-1.amazonaws.com
docker compose pull
docker compose up -d
docker compose logs -f backend   # watch it boot and bind 0.0.0.0:3001
```

#### A7. Get the DB + posters onto the server

`career.db` is **gitignored (not in the repo)**; posters **are** in the repo. Two options:

- **Generate fresh on the server (preferred, cleanest):** the DB auto-creates on first boot; then run the admin pipeline. Copy the committed posters into the volume first so cards have art:
  ```bash
  # on the server, with the repo cloned to ~/Career-Browser
  cp -r ~/Career-Browser/backend/data/posters/* /data/posters/
  # then open the admin UI and run autopilot:
  #   https://api.careerbrowser.app/admin
  ```
- **Migrate the existing local DB (keeps current ~375 professions/text):** copy the Windows `career.db` up. SQLite is in WAL mode — **stop the local server first** so the WAL is checkpointed, or copy the `-wal`/`-shm` files too.
  ```powershell
  # local Windows → server, via SSM-tunneled scp or S3 staging:
  aws s3 cp .\backend\data\career.db  s3://your-staging-bucket/career.db
  ```
  ```bash
  # on the server
  docker compose stop backend
  aws s3 cp s3://your-staging-bucket/career.db /data/career.db
  cp -r ~/Career-Browser/backend/data/posters/* /data/posters/
  docker compose start backend
  ```

#### A8. Verify (HTTPS + health check)

The app exposes `/api/health` and `/api/professions`:

```bash
curl -s https://api.careerbrowser.app/api/health          # expect 200 / ok
curl -s https://api.careerbrowser.app/api/professions | head
```

Confirm the cert is trusted (no `-k` needed) — that proves Android release builds will accept it.

#### A9. CORS and ongoing ops

- **Tighten CORS before go-live.** It's currently wide-open (dev). Lock the allowed origins to just what you ship: the Play/App Store app calls the API server-to-server from the device (no browser Origin), so you mainly need to allow the **web** build's origin and the `/admin` origin. Restrict `Access-Control-Allow-Origin` to those hosts in the Express CORS config and redeploy.
- **Redeploy a new version:** `docker buildx ... --push` from dev (A2), then on the server `docker compose pull && docker compose up -d`. Data is untouched — it lives on EBS, not in the image.
- **Backups:** enable scheduled **EBS snapshots** (AWS Backup / DLM) of the data volume; that captures both `career.db` and posters.
- **Health monitoring:** point an uptime check at `https://api.careerbrowser.app/api/health`.

---

### Option B — ECS Fargate + EFS + ALB (managed alternative)

Use the same ECR image (A2). Differences:

- **Persistence:** create an **EFS** file system, an access point at `/data`, and mount it into the task definition at `/data` (set `DB_PATH=/data/career.db`, `POSTERS_DIR=/data/posters`). EFS survives task restarts and deploys. ⚠️ SQLite over EFS/NFS works for this single-task, low-concurrency workload, but **run exactly one task** (`desiredCount: 1`, no rolling-overlap writers) — concurrent writers over NFS corrupt SQLite. Set the service to `minimumHealthyPercent: 0, maximumPercent: 100` so the old task stops before the new one starts.
- **TLS/HTTPS:** request an **ACM certificate** for `api.careerbrowser.app`, put an **ALB** in front, listener on **443** using that cert, target group forwarding to container port **3001**, health check path **`/api/health`**. ACM + ALB give managed HTTPS (no Caddy).
- **Secrets:** reference the SSM SecureString params directly in the task definition `secrets` block (`GEMINI_API_KEY`, `CLOUDFLARE_*`); non-secret env in the `environment` block, same values as A6. Give the task execution role `ssm:GetParameters` + `kms:Decrypt`.
- **Seeding the DB:** run a one-off task (or `aws ecs execute-command` into the running task) to copy posters from the repo and run the admin pipeline, exactly as A7, but writing to the EFS mount.
- **Cost:** Fargate task (0.25 vCPU / 0.5 GB) + ALB (~$16/mo fixed) + EFS storage dominate — roughly **$45–70/mo**, more than Option A, in exchange for no host to patch.

---

### Option C — Stateless refactor (later, for scale)

When traffic grows beyond one small box, make the API stateless so it can run multiple replicas:

- **Posters → S3 + CloudFront.** Upload `backend/data/posters/*.png` to an S3 bucket; serve via CloudFront CDN. Change poster-serving to return CloudFront URLs instead of streaming from `POSTERS_DIR`. Offloads the 292 MB of static art from the app and the volume.
- **DB → managed.** Migrate SQLite to **RDS** (Postgres) or **DynamoDB**. This requires code changes to the data layer (the app uses Node's built-in `node:sqlite`), so it's a real refactor, not config.
- With state externalized, the container becomes horizontally scalable behind the ALB (Option B) or App Runner, and `/data` persistence is no longer a constraint.

This is **not required for launch** — Option A meets all three launch requirements (HTTPS, persistence, low cost). Revisit C only when a single instance can't keep up.

---

### Launch checklist (AWS)

- [ ] Gemini key **rotated**; new key only in SSM, not in git/image/app
- [ ] ARM64 image built and pushed to ECR
- [ ] EBS (A) or EFS (B) mounted at `/data`; `DB_PATH=/data/career.db`, `POSTERS_DIR=/data/posters`
- [ ] Posters copied from repo into `/data/posters`; DB generated via `/admin` **or** migrated up
- [ ] Domain A-record/DNS → Elastic IP (A) or ALB (B); **HTTPS live and trusted**
- [ ] Security group: 443/80 open, **3001 not exposed**, SSH restricted or SSM-only
- [ ] CORS tightened to real origins
- [ ] `ADMIN_USER` + `ADMIN_PASS` set; `https://.../admin` asks for a login (a 503 means they are missing)
- [ ] `TRUST_PROXY=1` set (behind Caddy/ALB) so the AI rate limit is per real user, not shared
- [ ] `https://.../api/health` returns 200
- [ ] EBS snapshots / backups scheduled
- [ ] Final HTTPS base URL recorded — it becomes the Flutter `--dart-define=API_BASE_URL=https://api.careerbrowser.app` for the Play/App Store release builds

---

## 7. Wire the AWS URL into the App

Once the AWS backend is live on a trusted HTTPS URL (§6, A8), connect the app to it. This is the bridge step between "backend deployed" and "store builds".

- The app reads `API_BASE_URL` via `--dart-define` **at build time for release** (the `app/.env` file is dev-only). Record the final HTTPS endpoint (no trailing slash), e.g. `https://api.careerbrowser.app`.
- **It must be HTTPS and publicly reachable** — Android release blocks cleartext HTTP, and iOS ATS blocks plaintext HTTP on device. An `http://` URL fails silently on real devices.
- Build and smoke-test before store work:

```powershell
cd D:\Code\Learning\Tinder\Career-Browser-portable\app
flutter build apk --release --dart-define=API_BASE_URL=https://<aws-host>
# install on a real device, confirm posters + professions load over HTTPS
```

- Tighten backend **CORS** to real origins now (§6, A9) — web + `/admin`.
- The same `--dart-define=API_BASE_URL=https://<aws-host>` value is reused verbatim in the Play Store build (§8) and the App Store build (§9).

---

## 8. Publish to Google Play Store (Android)

This publishes the Flutter app (`applicationId` / `namespace` = `com.careerbrowser.career_browser`, current `version: 0.2.0+1`) as a signed Android App Bundle (`.aab`) to Google Play.

**Current signing state (updated 17 Dec 2026): an upload keystore already exists.** It was found in an old local copy on the Mac and moved into the project's gitignored path, where Gradle picks it up:

| Item | Value |
|---|---|
| Files | `app/android/release-key.jks` + `app/android/key.properties` (both gitignored, **not in the repo**; currently only on the Mac at `~/Documents/Github/Career-Browser`) |
| Alias | `careerbrowser` |
| Owner (DN) | `CN=Cinute InfoMedia, OU=Career Browser, O=Cinute InfoMedia, L=Pune, ST=Maharashtra, C=IN` |
| Created / valid until | 14 Jun 2026 → 30 Oct 2053 |
| Cert SHA-256 | `F9:3B:A7:76:A0:CE:DA:29:8B:32:4A:19:AD:49:3E:57:97:BA:CA:98:05:6F:47:B6:F9:F2:25:F0:E8:C3:BC:C8` |

- The store password in `key.properties` was verified against the keystore. `key.properties` has Windows (CRLF) line endings; Gradle's `Properties.load` handles that, but strip `\r` if you read it with shell tools.
- **Open questions before the first Play upload:** (1) back the keystore + passwords up to a company vault — this Mac is the only copy; (2) confirm whether this key was ever registered in Play Console. If an app already exists there, the upload must use this exact key (compare the SHA-256 above with Play Console → App integrity).
- The Gradle wiring is in `app/android/app/build.gradle.kts`: it loads `android/key.properties` when present and uses the `release` signing config; when the file is absent it **silently falls back to the debug key**. Always confirm the `.aab` is signed with `careerbrowser` (step 4) before uploading.

> Prerequisites: a reachable **HTTPS** AWS backend URL (§7), the app icon/splash (already configured), and a Google Play Console account.

### 1. (Only if the keystore is lost or never used) Generate a new upload keystore (`keytool`)

Skip steps 1–2 while the existing `careerbrowser` keystore above is available. Run once, from `D:\Code\Learning\Tinder\Career-Browser-portable\app\android` (Windows / PowerShell). `keytool` ships with the JDK that Flutter uses; if it is not on PATH, use the full path, e.g. `& "$env:JAVA_HOME\bin\keytool.exe"`.

```powershell
cd D:\Code\Learning\Tinder\Career-Browser-portable\app\android
keytool -genkeypair -v `
  -keystore release-key.jks `
  -storetype JKS `
  -keyalg RSA -keysize 2048 -validity 10000 `
  -alias upload
```

- You will be prompted for a **store password**, a **key password** (you can reuse the store password), and a distinguished name (org / locality). Record these in a password manager — **losing this keystore means you can never ship an update under the same app** (unless enrolled in Play App Signing key reset).
- This writes `release-key.jks` into `app/android/`. That file is **gitignored** (along with `key.properties`) — confirm it never gets committed.

### 2. (Only with a new keystore) Create `android/key.properties`

Create `D:\Code\Learning\Tinder\Career-Browser-portable\app\android\key.properties` (this exact path — Gradle reads `rootProject.file("key.properties")`):

```properties
storePassword=<the store password you just set>
keyPassword=<the key password you just set>
keyAlias=upload
storeFile=release-key.jks
```

Notes:
- `storeFile` is resolved relative to `app/android/` (where `key.properties` lives), so the bare filename `release-key.jks` is correct when the keystore sits next to this file.
- `key.properties` and `*.jks` are already in `.gitignore`. **Never commit either.** Commit a `key.properties.template` with empty values instead if you want a reference in the repo.
- No Gradle edit is required: on the next release build, `hasReleaseKeystore` becomes true and the `release` build type uses `signingConfigs.getByName("release")` automatically.

### 3. App icon / splash and version bump

- Icons and splash are already configured (`app/flutter_launcher_icons.yaml`, `app/flutter_native_splash.yaml`). If you changed source art, regenerate before building:
  ```powershell
  cd D:\Code\Learning\Tinder\Career-Browser-portable\app
  dart run flutter_launcher_icons
  dart run flutter_native_splash:create
  ```
- Bump the version for every upload. Play rejects an `.aab` whose `versionCode` already exists. Edit `app/pubspec.yaml`:
  ```yaml
  # version: <versionName>+<versionCode>
  version: 0.2.1+2   # was 0.2.0+1 — bump the +N on every store upload
  ```
  The `+N` (build number) drives `flutter.versionCode`; the part before `+` is the user-visible `versionName`.

### 4. Build the release App Bundle

Play Store wants an **App Bundle** (`.aab`), not an APK. Pass the AWS HTTPS URL via `--dart-define`:

```powershell
cd D:\Code\Learning\Tinder\Career-Browser-portable\app
flutter clean
flutter pub get
flutter build appbundle --release --dart-define=API_BASE_URL=https://<your-aws-https-url>
```

- Replace `<your-aws-https-url>` with the real HTTPS endpoint of the deployed AWS backend (no trailing slash), e.g. `https://api.careerbrowser.example.com`. It must be HTTPS and reachable from the public internet — a release build will **not** talk to plain `http://`.
- Output: `app/build/app/outputs/bundle/release/app-release.aab`. Confirm it is signed with the upload key (not debug): `keytool -list -printcert -jarfile build\app\outputs\bundle\release\app-release.aab` should show the `careerbrowser` cert (`CN=Cinute InfoMedia`, SHA-256 `F9:3B:A7:76:…:BC:C8`, see §8), not the Android debug cert.
- Enroll in **Play App Signing** when you create the app (default and recommended): you upload with the *upload* key, Google re-signs with the *app signing* key it holds. Keep your upload keystore safe regardless.

### 5. Play Console setup (one-time per app)

1. **Account:** register at <https://play.google.com/console> — **$25 one-time** developer registration fee. For an organization account, identity verification (D-U-N-S, etc.) can take days — start early.
2. **Create app:** name "Career Browser", default language, type = App, Free. Package name is fixed by the bundle: `com.careerbrowser.career_browser`.
3. **Store listing:** app title, short description, full description; **screenshots** (phone required; 7-inch and 10-inch tablet if you declare tablet support); **feature graphic** (1024×500 PNG/JPG); app icon (512×512). Use real swipe-deck / assessment / profile screens.
4. **Content rating** questionnaire (IARC). Answer honestly — this app targets minors, so expect a rating in the everyone/teen range.
5. **Data safety** form: declare exactly what the backend collects (free-text "My interests", assessment answers, saved careers, streak/badge data), whether it is transmitted off-device (it is — to the AWS API), encryption in transit (HTTPS = yes), and whether users can request deletion. Must match what the app actually does.
6. **Privacy policy URL** (required): the app already has in-app legal/privacy screens — **host that policy at a public URL** (e.g. an S3/CloudFront static page or a `/privacy` route on the AWS backend) and paste the URL here. It must stay reachable.
7. **Target audience & content (Play Families):** the app is for students **aged 12–20**, which includes children. In Play Console → *Policy → App content → Target audience and content*, declaring an age range that includes under-13 (or 13–17) subjects the app to the **Families / Designed for Families** and **Play Families** policies: no behavioral ads to children, COPPA/GDPR-K compliance, stricter data-safety and content rules, and possible app review. Review the Families policy before submitting and make sure the backend's data handling complies (no ad SDKs targeting minors, parental-consent considerations). This is the highest-risk compliance area for this app — do not skip it.
8. **Target API level:** Play enforces a minimum `targetSdk` for new uploads (raised annually). Flutter's default `flutter.targetSdkVersion` usually satisfies the current requirement; if Play rejects the bundle for a stale target, raise `targetSdk` (via the Flutter SDK / an explicit `targetSdk = NN` in `defaultConfig`) and rebuild.
9. **Countries / regions:** select availability (e.g. India-first given the audience).

### 6. Upload and roll out

Use a staged rollout rather than going straight to Production:

1. **Internal testing** — create a track, upload `app-release.aab`, add tester emails, verify install + that the app reaches the AWS HTTPS backend (data loads, posters render).
2. **Closed testing** — wider tester group; required to accumulate testers before Production for newer personal accounts.
3. **Production** — submit for review, then roll out (start at a staged percentage, e.g. 20%, and ramp to 100%).

For every subsequent release: bump `version` in `pubspec.yaml` (step 3), rebuild with the same `--dart-define=API_BASE_URL=...` (step 4), and upload the new `.aab` to the chosen track.

---

## 9. Publish to Apple App Store (iOS)

> **BLOCKER — you need a Mac.** Every command in this section after step 0 (`flutter create`, `flutter build ipa`, `xcodebuild`, Xcode signing, Transporter upload) requires **macOS + Xcode**. The current dev machine is **Windows 11 / PowerShell** and **cannot build or sign an iOS app at all** — there is no CLI workaround, no Docker image, no cross-compile. Pick one of these before doing anything else:
>
> 1. **A physical Mac** (or a borrowed/rented one). Install Xcode from the App Store, then run `xcode-select --install` and `sudo xcodebuild -license accept`.
> 2. **Mac-in-the-cloud CI — recommended for a Windows team.** [Codemagic](https://codemagic.io) has first-class Flutter iOS support (handles signing, TestFlight and App Store Connect upload from a `codemagic.yaml`). [MacStadium](https://www.macstadium.com) / [AWS EC2 Mac instances](https://aws.amazon.com/ec2/instance-types/mac/) give a raw rented Mac.
> 3. **GitHub Actions `macos-latest` runners** (free minutes on public repos; this repo is public). Build `.ipa` in CI and upload with `xcrun altool` / `fastlane`.
>
> Pick the path, but still read the whole section — the project setup (bundle ID, Info.plist, dart-define, App Store Connect listing) is identical whichever machine runs the build.

### Prerequisites (one-time, on the Mac)

- **Apple Developer Program membership — $99/year**, enrolled at <https://developer.apple.com/programs/>. Required to create signing certificates, provisioning profiles, and an App Store Connect app record. An individual enrollment is fine; an **Organization** enrollment (needs a D-U-N-S number) lets you publish under "Cinute InfoMedia" as the seller name — decide this early, it is slow to change later.
- **Age rating note:** this app targets **minors (ages 12–20)**. Apple scrutinizes apps aimed at children. You must fill the **Age Rating** questionnaire honestly and have a reachable **privacy policy URL** (the in-app legal/privacy screens already exist — host the same text at a public HTTPS URL for the App Store listing). If you market it as made for kids under 13 you additionally fall under Apple's **Kids Category** rules — avoid opting into the Kids Category unless you have reviewed those requirements, since they forbid most third-party analytics/ads and add consent gates.
- Flutter + the iOS toolchain installed on the Mac: `flutter doctor` should show Xcode and CocoaPods with no iOS blockers. Install CocoaPods if missing: `sudo gem install cocoapods`.

### Step 0 — Generate the missing `app/ios/` project

There is **no `app/ios/` folder in the repo yet.** `flutter create` regenerates only the missing platform scaffolding and **does not touch your Dart code** in `lib/`, your `pubspec.yaml`, or your assets.

```bash
# on the Mac, from the repo root clone
cd app
flutter create --platforms=ios --org com.careerbrowser .
flutter pub get
cd ios && pod install && cd ..
```

- `--org com.careerbrowser` makes the default bundle identifier `com.careerbrowser.careerBrowser` (Flutter camel-cases the project name `career_browser`). This mirrors the Android `applicationId` (`com.careerbrowser.career_browser`) as closely as iOS reverse-DNS rules allow. **Commit the generated `app/ios/` folder** (on a branch — see §11), but confirm `app/ios/` is not swallowed by a stale `.gitignore` entry.
- Verify the icons flattened correctly for iOS (alpha removed — the App Store rejects icons with transparency). `flutter_launcher_icons.yaml` already has `ios: true`; regenerate to be safe:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create   # launch screen, flutter_native_splash.yaml has ios: true
```

### Step 1 — Set bundle identifier, version, and signing in Xcode

```bash
open app/ios/Runner.xcworkspace   # ALWAYS the .xcworkspace, never Runner.xcodeproj (CocoaPods)
```

In Xcode, select the **Runner** target → **Signing & Capabilities**:

- **Bundle Identifier:** confirm `com.careerbrowser.careerBrowser`. This string must exactly match the App ID you register in step 2 and can never be changed after first submission.
- **Team:** select your Apple Developer team.
- **Automatically manage signing** (recommended): check it and let Xcode create the certificate + provisioning profile. For CI (Codemagic/GitHub Actions) you instead use **manual signing** — generate a Distribution certificate (`.p12`) and an **App Store** provisioning profile in the Apple Developer portal (Certificates, IDs & Profiles) and feed them to the CI secret store; Codemagic can also auto-manage this via an App Store Connect API key.

Version/build number come from `pubspec.yaml` (`version: 0.2.0+1` → CFBundleShortVersionString `0.2.0`, CFBundleVersion `1`). **Every upload to App Store Connect needs a unique build number** — bump the `+N` (e.g. `0.2.0+2`) for each new upload, or pass `--build-number` at build time.

### Step 2 — Register the App ID and create the App Store Connect record

1. In the [Apple Developer portal](https://developer.apple.com/account/resources/identifiers/list), register an **App ID** with the explicit bundle identifier `com.careerbrowser.careerBrowser`.
2. In [App Store Connect](https://appstoreconnect.apple.com) → **My Apps → +** → **New App**:
   - Platform: iOS
   - Name: **Career Browser** (must be unique across the App Store; have a fallback ready)
   - Primary language: English (India) or English (U.S.)
   - Bundle ID: pick the one registered above
   - SKU: any internal string, e.g. `career-browser-ios`

### Step 3 — Info.plist: permissions, ATS, and copy

Edit `app/ios/Runner/Info.plist`. Only declare permission strings for things the app actually does — undeclared usage that the API detects is an automatic rejection, and unused declared permissions also get rejected.

- **App Transport Security (ATS):** iOS blocks plaintext HTTP by default, which is fine — the AWS backend **must be HTTPS** anyway (same constraint as Android). **Do not add `NSAllowsArbitraryLoads`.** If everything talks to your HTTPS AWS URL, you need no ATS exception at all.
- The app loads remote poster images via `cached_network_image` over HTTPS — no permission string needed for network images.
- Add usage strings **only** for capabilities you ship. This app (swipe deck, assessments, bookmarks via `shared_preferences`) likely needs **none** of the camera/photos/location/mic/tracking strings. If you later add share-to-photo or similar, add the matching `NS*UsageDescription` key then.
- Set the display name shown under the icon:

```xml
<key>CFBundleDisplayName</key>
<string>Career Browser</string>
```

- Ensure the launch screen generated by `flutter_native_splash` is referenced (`UILaunchStoryboardName` → `LaunchScreen`).

### Step 4 — Build the release `.ipa` with the AWS backend URL baked in

The app reads `API_BASE_URL` via `--dart-define` at release build time (the `app/.env` file is only for dev). **You must pass the live HTTPS AWS URL** or the shipped app will have no backend:

```bash
cd app
flutter build ipa --release \
  --dart-define=API_BASE_URL=https://<your-aws-backend-domain>
```

- Replace `<your-aws-backend-domain>` with the real HTTPS URL produced by the AWS deployment section (e.g. `https://api.careerbrowser.example`). It **must** be `https://` — an `http://` URL will silently fail under ATS on real devices.
- Output: `app/build/ios/ipa/career_browser.ipa` plus an Xcode archive under `app/build/ios/archive/`.
- If `flutter build ipa` can't resolve signing non-interactively, open the archive in Xcode (`flutter build ipa` prints the archive path) and let Xcode Organizer handle export, or supply an `ExportOptions.plist`.

### Step 5 — Upload the build to App Store Connect

Any one of:

- **Xcode Organizer:** Window → Organizer → select the archive → **Distribute App → App Store Connect → Upload**.
- **Transporter** app (free, Mac App Store): drag in the `.ipa` and click **Deliver**.
- **Command line** (good for CI), using an App Store Connect API key:

```bash
xcrun altool --upload-app -f build/ios/ipa/career_browser.ipa \
  -t ios \
  --apiKey <KEY_ID> --apiIssuer <ISSUER_ID>
# (or the newer: xcrun notarytool / `fastlane deliver` / Codemagic's built-in publisher)
```

After upload, the build appears in App Store Connect under **TestFlight** after processing (several minutes to an hour).

### Step 6 — App Store Connect listing, privacy, ratings, compliance

Fill these in the app record before you can submit:

- **App information & listing:** description, keywords, support URL, marketing URL, promotional text, category (e.g. Education).
- **Screenshots:** required for **6.7" iPhone** (1290×2796) and **6.5" iPhone** (1242×2688 or 1284×2778); **6.9"** is accepted for newest devices. iPad screenshots (12.9") are required **only if** you enable iPad support. Generate these on the simulator: `flutter run` on the matching simulator and capture with `Cmd+S`, or use the Xcode simulator's screenshot.
- **App Privacy ("nutrition labels"):** declare every data type collected. Given `shared_preferences` + a backend that stores assessment results / saved careers / the AI profile, you likely collect **usage data and user content tied to the user**; the free-text "My interests" and assessment answers are user content sent to your server (and onward to Gemini server-side). Declare accurately. Provide the **privacy policy URL** (host the in-app privacy text publicly).
- **Age Rating:** complete the questionnaire. Because the audience is **12–20**, expect a 12+ rating; be truthful about any user-generated/free-text content.
- **Export compliance:** the app uses only standard HTTPS/TLS encryption. Answer "uses encryption → yes, but only standard/exempt encryption" → qualifies for the exemption (set `ITSAppUsesNonExemptEncryption` = `NO` in Info.plist to skip the prompt on every upload).
- **Sign-in / demo account:** if any screen is gated, provide reviewer demo credentials in **App Review Information**. (This app appears to have no login gate — note that for the reviewer so they aren't blocked.)

### Step 7 — TestFlight, then submit for review

1. In **TestFlight**, add the processed build. Internal testers (your team) can install immediately; external testers trigger a lightweight beta review. Test the real `.ipa` against the **live AWS HTTPS backend** on a physical device — confirm posters load, assessments save, and the AI endpoints respond.
2. When satisfied, go to the app's **App Store** tab, attach the build to the version (e.g. `0.2.0`), complete all listing/privacy/rating fields, and click **Add for Review → Submit**.
3. Review typically takes 1–3 days. Watch for rejections around the minor audience (privacy, data handling) and any undeclared permissions. Respond in **Resolution Center**.

### iOS gotchas to carry forward

- **No `app/ios/` exists until step 0 runs** — do not expect iOS build commands to work before `flutter create --platforms=ios .`.
- **Windows cannot do any of this.** Decide Mac vs. Codemagic/GitHub Actions `macos-latest` up front.
- **`API_BASE_URL` must be the HTTPS AWS URL passed via `--dart-define`** at build time; ATS blocks plaintext HTTP, so an `http://` backend will fail silently on device.
- **Never put the Gemini key (or any secret) in the iOS build** — same rule as Android; it is extractable from the `.ipa`. All AI keys stay server-side on AWS.
- **Bump the build number (`+N` in `pubspec.yaml`) on every App Store Connect upload** or the upload is rejected as a duplicate.
- Always open **`Runner.xcworkspace`**, never `Runner.xcodeproj`.

---

## 10. Security, Secrets & Inventory

The golden rule: **secrets never enter the app bundle or git — ever.**

### 10.1 What's gitignored and why

The following are **gitignored and NOT in the repo**. Anyone cloning the repo gets the code but none of these — they must be supplied out-of-band:

| File | What it is | Why it's out of git |
|------|-----------|---------------------|
| `backend/.env` | Backend runtime secrets (Gemini/Cloudflare/YouTube keys, DB_PATH, POSTERS_DIR, PORT) | Contains live API keys |
| `app/.env` | Flutter dev config (`API_BASE_URL` for local dev) | Environment-specific |
| `*.jks` (e.g. `app/android/release-key.jks`) | Android upload keystore | Signing key — leaking it lets others ship fake updates |
| `app/android/key.properties` | Keystore passwords + alias | Credentials for the `.jks` |
| `backend/data/career.db` (+ `career.db-wal`, `career.db-shm`) | SQLite database | Generated data, large, mutable |

Templates ARE committed and should be used to recreate the real files: `backend/.env.example` and `app/.env.example`.

**CRITICAL — the Gemini key was exposed.** The dev `GEMINI_API_KEY` was pasted into a chat session earlier, so it must be treated as compromised. **Rotate it at https://aistudio.google.com/apikey before any production go-live**, and put the new value only in the AWS host's secret store (or CI secret) — never back into a chat, never in git, never in the Flutter app.

**Where secrets are allowed to live:**
- Backend keys (Gemini, Cloudflare, YouTube): the **host's secret store / env only** (AWS SSM Parameter Store, Secrets Manager, or the ECS/App Runner task env; for a bare EC2 box, a root-owned `/data/backend.env` materialized from SSM). Never in the Docker image, never in git.
- Android signing: the `.jks` + `key.properties` stay on the build machine or in **CI secrets** (base64-encoded for GitHub Actions). Never committed.
- The Flutter app's only "secret" is the backend URL, injected at build time via `--dart-define=API_BASE_URL=...`. **The Gemini key must NEVER ship in the Flutter app** — an APK/IPA is trivially decompiled and the key would be extracted. All AI calls go server-side only.

### 10.2 Secrets inventory

| Secret | Where it lives | How to get / rotate it |
|--------|----------------|------------------------|
| `GEMINI_API_KEY` | `backend/.env` (dev); AWS secret store (prod) | Google AI Studio → https://aistudio.google.com/apikey → "Create API key". **Rotate the exposed one before go-live.** Model: `GEMINI_MODEL=gemini-2.5-flash`, images `GEMINI_IMAGE_MODEL=gemini-2.5-flash-image`. |
| `CLOUDFLARE_API_TOKEN` + `CLOUDFLARE_ACCOUNT_ID` | `backend/.env`; AWS secret store (prod) | Cloudflare dashboard → My Profile → API Tokens (token, Workers AI permission). Account ID is on the dashboard right sidebar. Only needed while `IMAGE_PROVIDER=cloudflare` (the default). |
| `YOUTUBE_API_KEY` | `backend/.env`; AWS secret store (prod) | Google Cloud Console → APIs & Services → Credentials → create API key, enable "YouTube Data API v3". **Optional** — backend runs without it. |
| Android upload keystore (`release-key.jks` + `key.properties`) | Build machine / CI secrets — **currently only on the Mac**, `~/Documents/Github/Career-Browser/app/android/` | **Exists** (alias `careerbrowser`, created 14 Jun 2026, valid to 2053; §8). **Back it up to a company vault now** — losing it means you can never update the Play listing with the same key (unless enrolled in Play App Signing). Only generate a new one (§8 step 1) if it is lost and was never used on Play. |
| Apple certificates + provisioning profiles | Apple Developer account / Xcode / CI (match or App Store Connect API key) | **Does not exist yet.** Requires a paid Apple Developer Program membership ($99/yr) and a Mac. Created via Xcode → Signing & Capabilities, or `fastlane match`. App Store Connect API key for CI: App Store Connect → Users and Access → Integrations → Keys. |

---

## 11. Conventions & Known Issues

### 11.1 Git / workflow conventions

- **Always work on a feature branch**, never commit directly to `main`:
  ```powershell
  git checkout -b feat/aws-backend-deploy
  ```
- **Open a PR to `main`** and let it be reviewed/merged. Use the authed `gh` CLI (`priyachoudhary-dev`):
  ```powershell
  gh pr create --base main --title "Deploy backend to AWS" --body "..."
  ```
- **Never force-push `main`** (`git push --force` against main is forbidden). The repo is PUBLIC and is at `2fb2d61` (run `git log` for the tip); keep history clean and additive.
- **Never commit the gitignored secret files** listed in §10.1. Before every commit, sanity-check:
  ```powershell
  git status
  git diff --cached --stat
  ```
  If you ever see `.env`, `*.jks`, `key.properties`, or `career.db` staged, unstage them immediately.
- **Posters are large** (`backend/data/posters/` = 178 PNGs, ~292 MB, already committed). Do **not** re-commit, move, or rewrite them — that would bloat history and slow every clone. Add new posters only when genuinely needed, and never `git add -A` blindly from the repo root.
- git identity on this machine is already set: `Priya Choudhary <choudharypriya719@gmail.com>`.

### 11.2 Known issues & cleanup TODOs

| # | Issue | Action |
|---|-------|--------|
| 1 | **Gemini key compromised** (pasted in chat) | Rotate at https://aistudio.google.com/apikey before go-live; store new value only in AWS secret store. |
| 2 | **Upload keystore: exists but has no backup** — found 17 Dec 2026 in an old local copy, moved to `app/android/` on the Mac (alias `careerbrowser`) | Back up `release-key.jks` + `key.properties` to a company vault; confirm whether it is registered in Play Console (§8). Gradle already uses it when `key.properties` exists; without it, release silently falls back to the debug key, which Play rejects. |
| 3 | **No `app/ios/` project** — iOS icons/splash configured (`flutter_launcher_icons.yaml`, `flutter_native_splash.yaml` have `ios:true`) but Runner project not generated | On a Mac: `cd app && flutter create --platforms=ios .` then regenerate icons/splash (§9 step 0). |
| 4 | **Backend URL not wired for prod** — app reads `API_BASE_URL` via `--dart-define` (release) or `app/.env` (dev); emulator uses `http://10.0.2.2:3001` | After AWS is live, build release with `--dart-define=API_BASE_URL=https://<aws-host>`. **Must be HTTPS** — Android release blocks cleartext HTTP (§7). |
| 5 | **CORS is wide-open** (dev setting in backend) | Tighten to the app's real origins before production (§6 A9). |
| 6 | **Stale UI copy** — Appearance screen "Light" option subtitle still says *"Bright magenta theme"* | Fix to describe the actual neutral + violet "Playful Discovery" light theme. The current design is confirmed to stay — this is a **label fix only, not a redesign**. |
| 7 | **`career.db` not in repo** (gitignored) | Seed it via the admin pipeline at `/admin` (auto-discovers + generates profession text via Gemini and images), OR migrate an existing local `data/career.db` onto the AWS persistent disk. Posters ARE in the repo so they can be copied into the image/volume (§6 A7). |
| 8 | **Admin auth was opt-in** — `/admin` was open unless `ADMIN_USER`/`ADMIN_PASS` were set, and they were undocumented | **Fixed** (branch `fix/backend-security-hardening`): in production `/admin` now locks (503) without both values; documented in `backend/.env.example` and §6 A5. Set them in SSM. |
| 9 | **No rate limit on Gemini-backed endpoints** (`/api/interests`, `/api/narrative`) | **Fixed**: per-IP limit, default 10/min shared across both endpoints (`AI_RATE_LIMIT_PER_MINUTE`), returns 429. Needs `TRUST_PROXY=1` behind Caddy/ALB (§6 A6). In-memory, so valid for a single instance only. |
| 10 | **npm vulnerabilities** (critical `proxy-addr`, high `body-parser`, moderate `qs`) | **Fixed**: `npm audit fix` → Express 4.22.3, `npm audit` reports 0. Re-run `npm audit` before each deploy. |
| 11 | **Fresh clone: Flutter build needs `app/.env`** — `pubspec.yaml` lists `.env` as an asset but it is gitignored | Run `cp app/.env.example app/.env` before building. Everything in `app/.env` is bundled into the APK/IPA — never put secrets there. |

---

## 12. Prioritized Roadmap Checklist

Do these in order — each step unblocks the next.

- [ ] **Step 0 — Prep (do before anything):** Rotate the Gemini key (TODO #1). Decide the AWS shape: persistent disk (EBS on EC2, or EFS on ECS) so SQLite + posters survive restarts — **OR** migrate DB → managed store and posters → S3. Simplest path that matches the current Dockerfile: a single container with a persistent volume mounted at `/data` (`DB_PATH=/data/career.db`, `POSTERS_DIR=/data/posters`), exactly like the existing Fly.io setup → **Option A in §6.**
- [ ] **Step 1 — Deploy backend to AWS (HTTPS):** Build `backend/Dockerfile` for ARM64, push to ECR, run on EC2 behind Caddy auto-HTTPS (Option A) or ECS+ALB+ACM (Option B). Mount persistent storage at `/data`. Put all keys in SSM/secret store. Copy posters from the repo into `/data/posters` and seed/migrate `career.db` (TODO #7). Verify `GET https://<host>/api/health` and `/api/professions`. The existing `backend/fly.toml` / `backend/DEPLOY.md` are Fly.io-specific references only — AWS is now the target.
- [ ] **Step 2 — Wire the AWS URL into the app:** Build Flutter release with `--dart-define=API_BASE_URL=https://<aws-host>` (TODO #4, §7). Confirm the app loads posters + professions over HTTPS from a real device. Tighten CORS to the app origin (TODO #5).
- [ ] **Step 3 — Android → Google Play:** Back up the existing `careerbrowser` upload keystore and confirm its Play Console status (TODO #2), bump `version` in `pubspec.yaml` (currently `0.2.0+1`), build `flutter build appbundle --dart-define=API_BASE_URL=https://<aws-host>`, and upload the `.aab` to the Play Console (applicationId `com.careerbrowser.career_browser`). Fix the stale theme label (TODO #6) along the way.
- [ ] **Step 4 — iOS → App Store (needs a Mac):** Generate `app/ios/` (TODO #3), regenerate icons/splash, set up Apple Developer signing (certs/profiles — §10.2), build in Xcode / `flutter build ipa --dart-define=API_BASE_URL=https://<aws-host>`, and submit via App Store Connect.

**Throughout:** keep the current "Playful Discovery" design (confirmed), work on feature branches, open PRs to `main`, never force-push `main`, and never commit `.env`, `*.jks`, `key.properties`, or `career.db`.

---

## 13. Quick Reference

**Repo**
- GitHub: `https://github.com/priyachoudhary-dev/Career-Browser` (public)
- Branch `main`, HEAD `2fb2d61` (run `git log` for the tip), working tree clean (local == origin)
- `gh` authed as `priyachoudhary-dev`; git identity `Priya Choudhary <choudharypriya719@gmail.com>`
- Local path: `D:\Code\Learning\Tinder\Career-Browser-portable` (Windows 11 / PowerShell)

**Key paths**
- Flutter app: `app/` — Dart in `app/lib/`, theme in `app/lib/theme/{theme_config.dart, app_theme.dart}`
- Android signing config: `app/android/app/build.gradle.kts` (reads `app/android/key.properties`)
- Android keystore (exists, alias `careerbrowser`, Mac only — back it up): `app/android/release-key.jks` + `app/android/key.properties` (both gitignored)
- iOS project (to generate on a Mac): `app/ios/` (`Runner.xcworkspace`, `Runner/Info.plist`)
- Backend entrypoint: `backend/src/server.js`
- Backend container: `backend/Dockerfile` (node:22-alpine, EXPOSE 3001)
- DB (gitignored, not in repo): `backend/data/career.db` (+ `-wal`/`-shm`)
- Posters (committed, ~292 MB, 178 PNGs): `backend/data/posters/`
- Env templates (committed): `backend/.env.example`, `app/.env.example`
- Release build output: `app/build/app/outputs/bundle/release/app-release.aab` (Android), `app/build/ios/ipa/career_browser.ipa` (iOS)

**Ports & URLs**
- Backend: PORT `3001` (dev host `127.0.0.1`; container binds `0.0.0.0`)
- Android emulator → host: `http://10.0.2.2:3001`
- API endpoints: `/api/health`, `/api/professions`; admin UI: `/admin`
- Prod backend: HTTPS only (e.g. `https://api.careerbrowser.app`) — injected into release builds via `--dart-define=API_BASE_URL=`

**App identity**
- Flutter package name: `career_browser`; app version: `0.2.0+1` (bump `+N` on every store upload)
- Android `applicationId` / `namespace`: `com.careerbrowser.career_browser`
- iOS bundle id (after `flutter create --org com.careerbrowser`): `com.careerbrowser.careerBrowser`
- Design: "Playful Discovery" (neutral + violet `#7C5CFF`) — keep; theming is code-controlled, server-driven theming disabled

**Backend env var names**
`GEMINI_API_KEY` (required), `GEMINI_MODEL` (`gemini-2.5-flash`), `GEMINI_IMAGE_MODEL` (`gemini-2.5-flash-image`), `IMAGE_PROVIDER` (`cloudflare`|`gemini`|`pollinations`|`none`, default `cloudflare`), `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_IMAGE_MODEL`, `POLLINATIONS_MODEL`, `YOUTUBE_API_KEY` (optional), `PORT` (3001), `HOST`, `DB_PATH` (`/data/career.db` in prod), `POSTERS_DIR` (`/data/posters` in prod), `NODE_ENV`, `ADMIN_USER` + `ADMIN_PASS` (required in prod), `TRUST_PROXY` (`1` behind Caddy/ALB), `AI_RATE_LIMIT_PER_MINUTE` (`10`)

**App build-time var**
`API_BASE_URL` — via `--dart-define` for release, or `app/.env` for dev. Must be HTTPS for any shipped build.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
