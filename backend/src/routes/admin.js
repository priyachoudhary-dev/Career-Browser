// Admin surface — catalogue CRUD + pipeline control.

import { Router } from 'express';
import { timingSafeEqual } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { db, rowToObject } from '../db.js';
import { seedIfEmpty } from '../seed.js';
import {
  discoverOnce,
  generateAndStoreIndiaContext,
  getLog,
  getStatus,
  runOnce,
  start,
  stop,
  updateConfig,
} from '../pipeline.js';
import { DEFAULT_THEME, FONT_FAMILIES, validateAndMerge } from '../theme.js';
import { readActive as readActiveTheme } from './theme.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

export const adminRouter = Router();

// ── Auth ─────────────────────────────────────────────────────────────────
// HTTP Basic over HTTPS. Browsers natively prompt and remember the
// credentials, no session storage needed.
//
// Local dev (NODE_ENV != production) with no ADMIN_USER/ADMIN_PASS: open, so
// `npm run dev` stays friction-free.
// Production (NODE_ENV=production, which the Dockerfile sets) with no
// credentials: the whole admin surface is LOCKED (503) instead of open, so a
// server deployed without these env vars can never expose catalogue CRUD or
// the paid AI pipeline to the internet.
const ADMIN_USER = process.env.ADMIN_USER || '';
const ADMIN_PASS = process.env.ADMIN_PASS || '';
const AUTH_REQUIRED = !!(ADMIN_USER && ADMIN_PASS);
const IS_PRODUCTION = process.env.NODE_ENV === 'production';
const ADMIN_LOCKED = IS_PRODUCTION && !AUTH_REQUIRED;

if (ADMIN_LOCKED) {
  console.warn(
    '[admin] LOCKED: NODE_ENV=production but ADMIN_USER/ADMIN_PASS are not set. ' +
      '/admin will return 503 until both are configured.',
  );
} else if (!AUTH_REQUIRED) {
  console.warn('[admin] OPEN (dev mode): set ADMIN_USER and ADMIN_PASS to require a login.');
}

function safeEqual(a, b) {
  const ab = Buffer.from(a, 'utf8');
  const bb = Buffer.from(b, 'utf8');
  if (ab.length !== bb.length) {
    // Compare against itself to avoid early-exit timing differences.
    timingSafeEqual(ab, ab);
    return false;
  }
  return timingSafeEqual(ab, bb);
}

adminRouter.use((req, res, next) => {
  if (ADMIN_LOCKED) {
    return res
      .status(503)
      .type('text/plain')
      .send('Admin is disabled: set ADMIN_USER and ADMIN_PASS on the server.');
  }
  if (!AUTH_REQUIRED) return next();
  const header = req.headers.authorization || '';
  if (header.startsWith('Basic ')) {
    const decoded = Buffer.from(header.slice(6), 'base64').toString('utf8');
    const idx = decoded.indexOf(':');
    if (idx > 0) {
      const user = decoded.slice(0, idx);
      const pass = decoded.slice(idx + 1);
      if (safeEqual(user, ADMIN_USER) && safeEqual(pass, ADMIN_PASS)) {
        return next();
      }
    }
  }
  res.set('WWW-Authenticate', 'Basic realm="Career Browser admin", charset="UTF-8"');
  res.status(401).type('text/plain').send('Authentication required');
});

// ── HTML page ────────────────────────────────────────────────────────────
adminRouter.get('/', async (_req, res) => {
  try {
    const html = await readFile(
      resolve(__dirname, '..', 'admin', 'index.html'),
      'utf8',
    );
    res.setHeader('Content-Type', 'text/html; charset=utf-8');
    res.send(html);
  } catch (e) {
    res.status(500).send(`Admin UI missing: ${e?.message}`);
  }
});

// ── Catalogue ────────────────────────────────────────────────────────────
const listStmt = db.prepare(`
  select slug, name, category, emoji, short_hint, poster_front_url,
         is_generated, updated_at, created_at
  from professions
  order by case when is_generated = 0 then 0 else 1 end, category, name
`);

adminRouter.get('/api/professions', (_req, res) => {
  res.json({ professions: listStmt.all().map(rowToObject) });
});

adminRouter.get('/api/professions/:slug', (req, res) => {
  const row = db.prepare('select * from professions where slug = ?').get(req.params.slug);
  if (!row) return res.status(404).json({ error: 'not found' });
  res.json({ profession: rowToObject(row) });
});

adminRouter.post('/api/professions', (req, res) => {
  const { slug, name, category, emoji, short_hint } = req.body ?? {};
  if (!slug || !name || !category) {
    return res.status(400).json({ error: 'slug, name, and category are required' });
  }
  const cleanSlug = String(slug).toLowerCase().replace(/[^a-z0-9-]+/g, '-').replace(/^-+|-+$/g, '');
  try {
    db.prepare(`
      insert into professions (slug, name, category, emoji, short_hint, is_generated)
      values (@slug, @name, @category, @emoji, @short_hint, 0)
    `).run({
      slug: cleanSlug,
      name,
      category,
      emoji: emoji ?? null,
      short_hint: short_hint ?? null,
    });
    const row = db.prepare('select * from professions where slug = ?').get(cleanSlug);
    res.json({ profession: rowToObject(row) });
  } catch (e) {
    res.status(500).json({ error: String(e?.message ?? e) });
  }
});

adminRouter.put('/api/professions/:slug', (req, res) => {
  const slug = req.params.slug;
  const allowed = ['name', 'category', 'emoji', 'short_hint'];
  const updates = {};
  for (const k of allowed) {
    if (req.body && Object.prototype.hasOwnProperty.call(req.body, k)) {
      updates[k] = req.body[k];
    }
  }
  if (Object.keys(updates).length === 0) {
    return res.status(400).json({ error: 'No editable fields supplied' });
  }
  const set = Object.keys(updates).map((k) => `${k} = @${k}`).join(', ');
  db.prepare(`update professions set ${set}, updated_at = current_timestamp where slug = @slug`)
    .run({ ...updates, slug });
  const row = db.prepare('select * from professions where slug = ?').get(slug);
  if (!row) return res.status(404).json({ error: 'not found' });
  res.json({ profession: rowToObject(row) });
});

adminRouter.delete('/api/professions/:slug', (req, res) => {
  const info = db.prepare('delete from professions where slug = ?').run(req.params.slug);
  res.json({ deleted: info.changes });
});

/**
 * Mark a single profession as "needs regeneration" — pipeline will pick it up.
 * Or trigger immediate generation when ?immediate=1.
 */
adminRouter.post('/api/professions/:slug/regenerate', async (req, res) => {
  const slug = req.params.slug;
  const row = db.prepare('select * from professions where slug = ?').get(slug);
  if (!row) return res.status(404).json({ error: 'not found' });
  db.prepare('update professions set is_generated = 0, updated_at = current_timestamp where slug = ?').run(slug);
  // Move to the front of the queue (by clearing created_at).
  db.prepare("update professions set created_at = datetime('now', '-1 day') where slug = ?").run(slug);
  res.json({ ok: true });
});

adminRouter.post('/api/seed', (_req, res) => {
  seedIfEmpty();
  res.json({ ok: true });
});

// ── India context (Agent F) ──────────────────────────────────────────────
// On-demand structured India context (education ladder, INR salary bands,
// demand outlook). Independent of the main generation pipeline — operators
// can backfill any subset of the catalog at any time.

adminRouter.post('/api/india/regenerate', async (req, res) => {
  const slug = (req.body?.slug ?? '').toString().trim();
  if (!slug) return res.status(400).json({ error: 'slug is required' });
  const row = db.prepare(
    'select slug, name, category, what_they_do from professions where slug = ?',
  ).get(slug);
  if (!row) return res.status(404).json({ error: 'not found' });
  try {
    const ctx = await generateAndStoreIndiaContext(row);
    res.json({ ok: true, slug, india_context: ctx });
  } catch (e) {
    res.status(500).json({ error: String(e?.message ?? e) });
  }
});

/**
 * Bulk-fill India context for every generated profession that does NOT yet
 * have it. Throttled (one every 5s by default) to stay inside Gemini quotas.
 * Runs in the background and returns immediately with a job summary; check
 * pipeline_log entries with kind='generate' message starting "india-context"
 * for progress.
 */
let _indiaBulkJob = null;

adminRouter.post('/api/india/bulk', async (req, res) => {
  if (_indiaBulkJob?.running) {
    return res.status(409).json({ error: 'bulk job already running', progress: _indiaBulkJob });
  }
  const throttleMs = Math.max(500, Number(req.body?.throttle_ms) || 5000);
  const limit = Math.max(0, Number(req.body?.limit) || 0); // 0 = no cap
  const targets = db.prepare(`
    select slug, name, category, what_they_do
    from professions
    where is_generated = 1
      and (india_education_path is null
        or india_salary_data is null
        or india_demand_outlook is null)
    order by updated_at desc
  `).all();
  const queue = limit > 0 ? targets.slice(0, limit) : targets;

  _indiaBulkJob = {
    running: true,
    total: queue.length,
    done: 0,
    failed: 0,
    startedAt: new Date().toISOString(),
    currentSlug: null,
    lastError: null,
    throttleMs,
  };

  (async () => {
    for (const row of queue) {
      _indiaBulkJob.currentSlug = row.slug;
      try {
        await generateAndStoreIndiaContext(row);
        _indiaBulkJob.done++;
      } catch (e) {
        _indiaBulkJob.failed++;
        _indiaBulkJob.lastError = `${row.slug}: ${e?.message ?? e}`;
        console.warn('[india-bulk] failed', row.slug, e?.message);
      }
      _indiaBulkJob.currentSlug = null;
      if (throttleMs > 0) await new Promise((r) => setTimeout(r, throttleMs));
    }
    _indiaBulkJob.running = false;
    _indiaBulkJob.finishedAt = new Date().toISOString();
  })().catch((e) => {
    _indiaBulkJob.running = false;
    _indiaBulkJob.lastError = String(e?.message ?? e);
  });

  res.json({ ok: true, started: true, progress: _indiaBulkJob });
});

adminRouter.get('/api/india/bulk', (_req, res) => {
  res.json({ progress: _indiaBulkJob ?? { running: false, total: 0, done: 0, failed: 0 } });
});

// ── Pipeline ─────────────────────────────────────────────────────────────
adminRouter.get('/api/pipeline', (_req, res) => {
  res.json(getStatus());
});

adminRouter.put('/api/pipeline', (req, res) => {
  const cfg = updateConfig(req.body ?? {});
  res.json({ config: cfg, status: getStatus() });
});

adminRouter.post('/api/pipeline/start', (_req, res) => {
  res.json(start());
});

adminRouter.post('/api/pipeline/stop', (_req, res) => {
  res.json(stop());
});

adminRouter.post('/api/pipeline/run-once', async (_req, res) => {
  try {
    const result = await runOnce();
    res.json({ ok: true, profession: result });
  } catch (e) {
    res.status(500).json({ error: String(e?.message ?? e) });
  }
});

adminRouter.post('/api/pipeline/discover', async (req, res) => {
  try {
    const count = Number(req.body?.count) || 6;
    const added = await discoverOnce(count);
    res.json({ ok: true, added });
  } catch (e) {
    res.status(500).json({ error: String(e?.message ?? e) });
  }
});

adminRouter.get('/api/log', (req, res) => {
  const limit = Math.min(500, Number(req.query.limit) || 50);
  const offset = Math.max(0, Number(req.query.offset) || 0);
  const total = db.prepare('select count(*) as n from pipeline_log').get().n;
  const entries = db.prepare(`
    select id, ts, kind, slug, message, duration_ms
    from pipeline_log
    order by id desc
    limit ? offset ?
  `).all(limit, offset);
  res.json({ entries, total, limit, offset });
});

// ── Theme ────────────────────────────────────────────────────────────────
adminRouter.get('/api/theme', (_req, res) => {
  const { theme, updated_at } = readActiveTheme();
  res.json({ theme, defaults: DEFAULT_THEME, fontFamilies: FONT_FAMILIES, updated_at });
});

adminRouter.put('/api/theme', (req, res) => {
  try {
    const merged = validateAndMerge(req.body ?? {});
    db.prepare(
      'update theme_config set config = ?, updated_at = current_timestamp where id = 1',
    ).run(JSON.stringify(merged));
    const { theme, updated_at } = readActiveTheme();
    res.json({ theme, updated_at });
  } catch (e) {
    res.status(400).json({ error: String(e?.message ?? e) });
  }
});

adminRouter.post('/api/theme/reset', (_req, res) => {
  db.prepare(
    'update theme_config set config = null, updated_at = current_timestamp where id = 1',
  ).run();
  const { theme, updated_at } = readActiveTheme();
  res.json({ theme, updated_at });
});

/** Delete all activity log entries. */
adminRouter.delete('/api/log', (_req, res) => {
  const info = db.prepare('delete from pipeline_log').run();
  // Reset the autoincrement counter so IDs start fresh.
  try { db.prepare("delete from sqlite_sequence where name = 'pipeline_log'").run(); } catch { /* ignore */ }
  res.json({ deleted: info.changes });
});
