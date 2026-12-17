# Career Browser — setup on a new system

Use this guide after extracting `Career-Browser-portable.zip`.

## Prerequisites

Install on the new machine:

| Tool | Version | Check |
|------|---------|-------|
| **Node.js** | 20+ (22 recommended) | `node -v` |
| **npm** | comes with Node | `npm -v` |
| **Flutter** | 3.41+ | `flutter --version` |
| **Android Studio** (optional) | for emulator / APK builds | SDK + emulator |

Run once after installing Flutter:

```powershell
flutter doctor
```

Fix anything marked with ✗ (Android licenses: `flutter doctor --android-licenses`).

---

## 1. Extract the zip

Extract to any folder, e.g. `D:\Career Browser\`.

---

## 2. Backend

```powershell
cd backend
npm install
npm start
```

Expected output:

```
[server] Career Browser backend ready on http://127.0.0.1:3001
[server]   admin     -> http://127.0.0.1:3001/admin
```

Open **http://127.0.0.1:3001/admin** to manage professions.

### Environment (`backend/.env`)

Already included in this zip. If you need to recreate it:

```powershell
copy .env.example .env
```

Then set at minimum:

- `GEMINI_API_KEY` — required for AI content generation
- `IMAGE_PROVIDER` — `gemini`, `cloudflare`, or `pollinations`

---

## 3. Flutter app

In a **new terminal**:

```powershell
cd app
flutter pub get
```

### Run on Android emulator

```powershell
flutter emulators --launch LingoMate_Phone   # or your AVD name
flutter run -d emulator-5554
```

Emulator reaches the host backend at `http://10.0.2.2:3001`.

### Run on Chrome (web)

```powershell
flutter run -d chrome
```

### Run on a physical Android phone

1. Build APK:

   ```powershell
   flutter build apk --release --split-per-abi
   ```

2. Install **`app-arm64-v8a-release.apk`** (most modern phones) from:
   `app\build\app\outputs\flutter-apk\`

3. Set `API_BASE_URL` in `app/.env` to your PC's LAN IP if using local backend:
   `API_BASE_URL=http://192.168.x.x:3001`

   Or keep the hosted backend URL already in `.env`.

---

## 4. What's included in the zip

| Included | Why |
|----------|-----|
| `app/` source + `pubspec.lock` | Flutter app |
| `backend/` source + `package-lock.json` | Node backend |
| `backend/data/posters/` | Generated profession images (~290 MB) |
| `backend/.env`, `app/.env` | Ready-to-run config (contains API keys — keep private) |
| `.env.example` files | Templates if you need to reset config |

| Excluded (reinstall on new machine) | Why |
|-------------------------------------|-----|
| `node_modules/` | Run `npm install` |
| `app/build/`, `app/.dart_tool/` | Run `flutter pub get` / build fresh |
| `logs/`, `screenshots/`, dev scratch | Not needed |

---

## 5. Troubleshooting

**Backend won't start — port in use**

```powershell
netstat -ano | findstr :3001
taskkill /PID <pid> /F
```

**Emulator can't find system image**

Install via Android Studio → SDK Manager → Android 34 → Google APIs x86_64.

**Gradle `abiFilters` / `splits` error on `flutter run`**

Already fixed in `app/android/app/build.gradle.kts`. Use `flutter build apk --split-per-abi` for release APKs.

**App shows no careers**

- If using local backend: open admin and seed/generate professions.
- If using hosted API: check `app/.env` → `API_BASE_URL`.

---

## Quick reference

```
Career Browser/
├── app/              Flutter (Android + Web)
├── backend/          Node + Express + SQLite + Gemini
├── README.md         Project overview
└── TRANSFER_SETUP.md ← you are here
```
