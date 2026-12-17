# Career Browser — Backend

Local Node.js + Express + SQLite server. Powers the Flutter app's swipe deck,
profession detail pages, interest matching, and the admin UI.

```
backend/
├── .env                        # GEMINI_API_KEY etc (gitignored)
├── data/career.db              # SQLite database (gitignored)
└── src/
    ├── server.js               # Express entry
    ├── db.js                   # SQLite + schema bootstrap
    ├── seed.js / seed-data.js  # 60 starter professions
    ├── gemini.js               # Gemini text generation + interest matching
    ├── images.js               # Pollinations poster URL builder
    ├── routes/
    │   ├── professions.js      # GET /api/professions, GET /api/professions/:slug
    │   ├── interests.js        # POST /api/interests
    │   └── admin.js            # /admin (HTML) + /admin/api/* CRUD
    └── admin/index.html        # Admin UI (vanilla JS)
```

## Setup

```bash
cd backend
npm install
# .env is pre-filled for the prototype. Edit if you change keys/ports.
npm start
```

Console will show:

```
[server] Career Browser backend ready on http://127.0.0.1:3001
[server]   admin     → http://127.0.0.1:3001/admin
[server]   public    → http://127.0.0.1:3001/api/professions
[server]   health    → http://127.0.0.1:3001/api/health
```

## What lives where

| Concern             | File |
|---------------------|------|
| Add / edit / delete profession | `routes/admin.js` |
| Trigger Gemini generation      | `routes/admin.js` + `gemini.js` + shared `generateAndSave` in `routes/professions.js` |
| Posters (front + back)         | `images.js` (Pollinations URLs, deterministic per slug) |
| Interest matching              | `routes/interests.js` + `gemini.js#matchInterests` |
| Schema                         | `db.js` (auto-created on first boot) |

## API quick reference

Public (the Flutter app talks to these):

```
GET  /api/professions
GET  /api/professions/:slug      # auto-generates on first hit, then caches
POST /api/interests              # body: { interests: "..." }
GET  /api/health
```

Admin (used by the HTML page; safe to curl too):

```
GET  /admin                      # HTML control panel
GET  /admin/api/professions
GET  /admin/api/professions/:slug
POST /admin/api/professions
PUT  /admin/api/professions/:slug
DELETE /admin/api/professions/:slug
POST /admin/api/professions/:slug/generate
POST /admin/api/seed
```

## Notes

- **API key safety**: `GEMINI_API_KEY` lives only in `backend/.env`. Never
  shipped to clients. Rotate keys via https://aistudio.google.com/apikey if
  exposed.
- **Posters**: rendered by Pollinations.ai on first GET; cached at their CDN
  thereafter. No quota, no API key.
- **YouTube videos**: optional. Set `YOUTUBE_API_KEY` if you want video embeds.
- **CORS**: wide-open by default for local dev. Restrict in production.
