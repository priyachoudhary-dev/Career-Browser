# Career Browser

> Mobile-first, AI-powered career explorer for Indian students. Swipe through
> hand-picked professions, tap any card to flip and see what that career
> actually involves, run a free-text interest match to discover careers that
> fit YOU.

```
   ┌────────────────────┐         ┌────────────────────┐
   │ [AI poster image]  │         │ What we do?        │
   │                    │   tap   │ <paragraph>        │
   │                    │  ────▶  │                    │
   │  MARINE BIOLOGIST  │         │ • Collect samples  │
   │  Sciences          │         │ • Analyse in lab   │
   │  Tap to flip       │         │ • Monitor reefs    │
   │  Swipe for next    │         │ [ Explore → ]      │
   └────────────────────┘         └────────────────────┘
```

## Architecture

```
┌──────────────────────┐   HTTP   ┌──────────────────────────────┐
│  Flutter app         │ ──────▶  │  Node + Express backend      │
│  (Android / Web)     │          │                              │
│  • Swipe + flip      │          │  ┌────────────────────────┐  │
│  • Interests screen  │          │  │ SQLite (cache)         │  │
│  • Detail pages      │ ◀──────  │  └────────────────────────┘  │
└──────────────────────┘  cached  │  ┌────────────────────────┐  │
                                  │  │ Admin HTML UI          │  │
                                  │  └────────────────────────┘  │
                                  │              │               │
                                  │              ▼               │
                                  │  ┌────────────────────────┐  │
                                  │  │ Gemini 2.5 Flash       │  │
                                  │  │ Gemini 2.5 Flash Image │  │
                                  │  │ YouTube API (optional) │  │
                                  │  └────────────────────────┘  │
                                  │              ▲               │
                                  │  ┌────────────────────────┐  │
                                  │  │ Autopilot pipeline     │  │
                                  │  │ • auto-discover slugs  │  │
                                  │  │ • generate text+image  │  │
                                  │  │ • schedule + log       │  │
                                  │  └────────────────────────┘  │
                                  └──────────────────────────────┘
```

The Flutter app only ever sees professions whose content the admin pipeline
has finished generating, so there is no on-device generation, no
"still loading from AI" state, no exposed Gemini key.

## Repo layout

```
Career Browser/
├── app/             ← Flutter app (Android + Web)
├── backend/         ← Node + Express + SQLite + Gemini + Pollinations
└── README.md        ← you are here
```

## Quick start

You need: Node 22+, Flutter 3.41+, a Gemini API key.

### 1. Start the backend

```powershell
cd backend
npm install          # ~5s, no native modules
# Edit .env if you want — GEMINI_API_KEY is already filled in for prototype
npm start
```

Console will print:
```
[server] Career Browser backend ready on http://127.0.0.1:3001
[server]   admin     → http://127.0.0.1:3001/admin
[server]   public    → http://127.0.0.1:3001/api/professions
```

Open the **admin** URL in any browser to manage professions and trigger
content generation.

### 2. Start the Flutter app

```powershell
cd app
$env:PATH = "E:\flutter\bin;" + $env:PATH    # if flutter is not on PATH
flutter pub get
flutter run -d web-server --web-port 8765    # then open http://127.0.0.1:8765
# or
flutter run -d chrome
# or
flutter run -d <android-device-id>           # uses http://10.0.2.2:3001 for emulator
```

## Three things the app does

1. **Discover** — swipe through ~60 curated Indian-context professions. Each
   card flips on tap to show "What we do?" + 5-6 high-level responsibilities.
2. **Explore** — tap the Explore button on the back to open the full detail
   page (overview, day-in-life, education path, salary, growth, myths,
   YouTube videos). First open triggers Gemini generation; later opens load
   from SQLite instantly.
3. **My interests** — type a few sentences about hobbies, school subjects,
   things you love. Gemini returns the 6 best-fit careers with personalised
   reasons.

## Admin

At `http://127.0.0.1:3001/admin` you can:

- See the full catalogue with generation status
- Generate / regenerate a single profession (calls Gemini)
- Bulk-generate all pending professions
- Add a new profession (the Gemini call writes the rest)
- Delete professions
- View the raw DB record for any row

## Security notes

- **`backend/.env`** contains the Gemini key and is gitignored. **Never** put
  the key in the Flutter app — it ships to clients and can be extracted.
- The current dev key in `.env` was pasted in chat; **rotate it** at
  https://aistudio.google.com/apikey before any real deployment.
- The backend's CORS is wide-open for local dev; tighten before hosting.

## Tech

| Layer | Choice |
|---|---|
| Mobile | Flutter 3.41 (Android + Web) |
| Card flip | `flip_card` |
| Swipe | `appinio_swiper` |
| Backend | Node.js + Express |
| Database | SQLite via Node's built-in `node:sqlite` (zero native deps) |
| LLM | Gemini 2.5 Flash |
| Images | Pollinations.ai (free, no key) |
| Videos | YouTube Data API v3 (optional) |
| Markdown | `flutter_markdown` |
| Fonts | Google Fonts (Inter + Space Grotesk) |
