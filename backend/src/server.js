import 'dotenv/config';

import cors from 'cors';
import express from 'express';

// Last-resort safety nets: log and keep the process alive instead of crashing
// the whole backend on a single rogue promise. The pipeline already catches
// its own errors at the tick boundary; this guards against anything that slips
// past (e.g. regex hangs, third-party fetch throws after timeout, etc.).
process.on('unhandledRejection', (reason) => {
  console.error('[unhandledRejection]', reason);
});
process.on('uncaughtException', (err) => {
  console.error('[uncaughtException]', err);
});

import { POSTERS_DIR } from './posters.js';
import { rateLimit } from './rateLimit.js';
import { autoStartIfEnabled } from './pipeline.js';
import { adminRouter } from './routes/admin.js';
import { feedbackRouter } from './routes/feedback.js';
import { interestsRouter } from './routes/interests.js';
import { narrativeRouter } from './routes/narrative.js';
import { professionsRouter } from './routes/professions.js';
import { themeRouter } from './routes/theme.js';

const app = express();

// Behind a reverse proxy (Caddy / ALB on AWS) set TRUST_PROXY=1 so req.ip is
// the real client IP from X-Forwarded-For (needed for per-user rate limits).
// Left off by default: without a proxy in front, trusting that header would
// let any client fake its IP.
const TRUST_PROXY = (process.env.TRUST_PROXY || '').trim();
if (TRUST_PROXY) {
  app.set('trust proxy', /^\d+$/.test(TRUST_PROXY) ? Number(TRUST_PROXY) : TRUST_PROXY);
}

app.use(cors());
app.use(express.json({ limit: '256kb' }));

// Every call to these two endpoints costs a Gemini request, so cap them per
// client IP. One shared budget across both endpoints: default 10 calls per
// minute in total (a real student never needs more); override with
// AI_RATE_LIMIT_PER_MINUTE.
const aiLimitPerMinute = Number(process.env.AI_RATE_LIMIT_PER_MINUTE) || 10;
const aiRateLimit = rateLimit({ windowMs: 60_000, limit: aiLimitPerMinute, name: 'ai-limit' });

// Public API
app.use('/api/professions', professionsRouter);
app.use('/api/interests', aiRateLimit, interestsRouter);
app.use('/api/theme', themeRouter);
app.use('/api/feedback', feedbackRouter);
app.use('/api/narrative', aiRateLimit, narrativeRouter);

// Admin (HTML + JSON CRUD + pipeline control)
app.use('/admin', adminRouter);

// Static posters
app.use(
  '/posters',
  express.static(POSTERS_DIR, { maxAge: '7d', immutable: false }),
);

app.get('/api/health', (_req, res) => {
  res.json({
    ok: true,
    gemini_configured: !!process.env.GEMINI_API_KEY,
    youtube_configured: !!process.env.YOUTUBE_API_KEY,
  });
});

app.get('/', (_req, res) => res.redirect('/admin'));

const PORT = Number(process.env.PORT) || 3001;
const HOST = process.env.HOST || '127.0.0.1';

// Auto-seeding is disabled. The admin owns the catalogue and can populate it
// via the "Add profession" form, Gemini auto-discovery, or the "Re-run seed
// list" button (POST /admin/api/seed) on demand.

app.listen(PORT, HOST, () => {
  const provider = (process.env.IMAGE_PROVIDER || 'cloudflare').toLowerCase();
  const providerNote = (() => {
    if (provider === 'pollinations') {
      return process.env.POLLINATIONS_API_KEY ? ' (authenticated)' : ' (anonymous queued)';
    }
    if (provider === 'cloudflare') {
      return process.env.CLOUDFLARE_API_TOKEN && process.env.CLOUDFLARE_ACCOUNT_ID
        ? ' (10k free neurons/day)'
        : ' (missing CLOUDFLARE_* creds)';
    }
    if (provider === 'gemini') return ' (paid)';
    if (provider === 'none') return ' (disabled)';
    return '';
  })();
  console.log(`[server] Career Browser backend ready on http://${HOST}:${PORT}`);
  console.log(`[server]   admin     -> http://${HOST}:${PORT}/admin`);
  console.log(`[server]   public    -> http://${HOST}:${PORT}/api/professions`);
  console.log(`[server]   posters   -> http://${HOST}:${PORT}/posters/<slug>.png`);
  console.log(`[server]   health    -> http://${HOST}:${PORT}/api/health`);
  console.log(`[server]   images    -> ${provider}${providerNote}`);
  autoStartIfEnabled();
});
