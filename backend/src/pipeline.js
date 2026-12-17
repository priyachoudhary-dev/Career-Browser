// Background auto-pilot pipeline.
//
// Reads pipeline_config from SQLite. While enabled, it picks the next
// pending profession, generates everything (text + banner image), and
// writes the row back. When the catalog runs dry and auto-discover is on,
// it asks Gemini for new professions and inserts them as pending.
//
// All activity is appended to `pipeline_log` for the admin UI.

import { db, encodeRow, rowToObject } from './db.js';
import {
  buildDetailBannerPrompt,
  buildPosterPrompt,
  discoverNewProfessions,
  fetchYouTubeVideos,
  generateImage,
  generateIndiaContext,
  generateProfessionContent,
} from './gemini.js';
import { savePoster } from './posters.js';

// India context (Agent F). Generated per-profession alongside the main content
// when INCLUDE_INDIA_CONTEXT=1, or on demand via the admin endpoints. Disabled
// by default in the pipeline so the existing run cost doesn't increase
// unexpectedly during catalog growth.
const INCLUDE_INDIA_CONTEXT = process.env.INCLUDE_INDIA_CONTEXT === '1';

/**
 * Generate India-context for a single row and persist it. Used by both the
 * main pipeline (opt-in) and the admin regenerate/bulk endpoints.
 *
 * @param {{slug:string, name:string, category:string, what_they_do?:string}} row
 */
export async function generateAndStoreIndiaContext(row) {
  const ctx = await generateIndiaContext({
    name: row.name,
    category: row.category,
    what_they_do: row.what_they_do ?? '',
  });
  const encoded = encodeRow({
    slug: row.slug,
    india_education_path: ctx?.education_path ?? null,
    india_salary_data:    ctx?.salary_data    ?? null,
    india_demand_outlook: ctx?.demand_outlook ?? null,
  });
  db.prepare(`
    update professions set
      india_education_path = @india_education_path,
      india_salary_data    = @india_salary_data,
      india_demand_outlook = @india_demand_outlook,
      updated_at           = current_timestamp
    where slug = @slug
  `).run(encoded);
  return ctx;
}

// ── in-memory state ──────────────────────────────────────────────────────
let timer = null;
const state = {
  running: false,
  currentSlug: null,
  startedAt: null,
  generatedCount: 0,
  discoveredCount: 0,
  failedCount: 0,
  lastTickAt: null,
  lastError: null,
};

// ── DB helpers ───────────────────────────────────────────────────────────
function getConfig() {
  const row = db.prepare('select * from pipeline_config where id = 1').get();
  return row;
}

function nextPending() {
  return db.prepare(`
    select * from professions
    where is_generated = 0
    order by created_at asc
    limit 1
  `).get();
}

function countPending() {
  return db.prepare('select count(*) as n from professions where is_generated = 0').get().n;
}

function countTotal() {
  return db.prepare('select count(*) as n from professions').get().n;
}

function existingSlugs() {
  return db.prepare('select slug from professions').all().map((r) => r.slug);
}

function log(kind, { slug, message, durationMs } = {}) {
  db.prepare(`
    insert into pipeline_log (kind, slug, message, duration_ms)
    values (@kind, @slug, @message, @duration_ms)
  `).run({
    kind,
    slug: slug ?? null,
    message: message ?? null,
    duration_ms: durationMs ?? null,
  });
}

// ── core unit of work ────────────────────────────────────────────────────
async function generateOne(row) {
  const slug = row.slug;
  const name = row.name;
  const category = row.category;
  state.currentSlug = slug;

  const t0 = Date.now();

  // Text runs in parallel with images. Images are SERIALIZED — Pollinations
  // rate-limits to one in-flight request per IP, so kicking off both at once
  // causes the second to 402. We generate the portrait first, then the banner.
  const textPromise = generateProfessionContent({ name, category });

  const imagesPromise = (async () => {
    let posterUrl = null;
    let bannerUrl = null;
    try {
      const bytes = await generateImage(
        buildPosterPrompt({ name, category }),
        { aspectRatio: '3:4' },
      );
      if (bytes) posterUrl = savePoster(slug, bytes); // <slug>.png
    } catch (e) {
      console.warn(`[pipeline] poster failed for ${slug}:`, e?.message);
      log('error', { slug, message: `poster: ${e?.message ?? e}` });
    }
    try {
      const bytes = await generateImage(
        buildDetailBannerPrompt({ name, category }),
        { aspectRatio: '16:9' },
      );
      if (bytes) bannerUrl = savePoster(slug, bytes, '-banner'); // <slug>-banner.png
    } catch (e) {
      console.warn(`[pipeline] banner failed for ${slug}:`, e?.message);
      log('error', { slug, message: `banner: ${e?.message ?? e}` });
    }
    return { posterUrl, bannerUrl };
  })();

  const content = await textPromise;
  const { posterUrl, bannerUrl } = await imagesPromise;
  const videos = await fetchYouTubeVideos(content?.video_search_queries ?? []);

  const updated = {
    slug,
    poster_front_url: posterUrl ?? row.poster_front_url ?? null,
    banner_url:      bannerUrl ?? row.banner_url ?? null,
    tagline: content.tagline ?? null,
    what_they_do: content.what_they_do ?? null,
    responsibilities: content.responsibilities ?? null,
    overview: content.overview ?? null,
    day_in_life: content.day_in_life ?? null,
    skills_needed: content.skills_needed ?? null,
    education_path: content.education_path ?? null,
    salary_range_india: content.salary_range_india ?? null,
    growth_trajectory: content.growth_trajectory ?? null,
    myths_vs_reality: content.myths_vs_reality ?? null,
    good_fit_if: content.good_fit_if ?? null,
    not_great_if: content.not_great_if ?? null,
    related_professions: content.related_professions ?? null,
    videos: videos.length ? videos : null,
    is_generated: 1,
  };

  const encoded = encodeRow(updated);

  db.prepare(`
    update professions set
      poster_front_url = @poster_front_url,
      banner_url       = @banner_url,
      tagline          = @tagline,
      what_they_do     = @what_they_do,
      responsibilities = @responsibilities,
      overview         = @overview,
      day_in_life      = @day_in_life,
      skills_needed    = @skills_needed,
      education_path   = @education_path,
      salary_range_india = @salary_range_india,
      growth_trajectory = @growth_trajectory,
      myths_vs_reality = @myths_vs_reality,
      good_fit_if      = @good_fit_if,
      not_great_if     = @not_great_if,
      related_professions = @related_professions,
      videos           = @videos,
      is_generated     = 1,
      updated_at       = current_timestamp
    where slug = @slug
  `).run(encoded);

  const ms = Date.now() - t0;
  log('generate', { slug, message: name, durationMs: ms });
  state.generatedCount++;

  // Opt-in: also generate Indian-context (education path, salary, demand) so
  // freshly-built professions land with full data. Failure is non-fatal — the
  // row remains is_generated=1 and admin can re-run via /admin/api/india/*.
  if (INCLUDE_INDIA_CONTEXT) {
    try {
      const fresh = db.prepare('select slug, name, category, what_they_do from professions where slug = ?').get(slug);
      await generateAndStoreIndiaContext(fresh);
      log('generate', { slug, message: `india-context: ${name}` });
    } catch (e) {
      log('error', { slug, message: `india-context: ${e?.message ?? e}` });
    }
  }

  state.currentSlug = null;
  return rowToObject(db.prepare('select * from professions where slug = ?').get(slug));
}

async function discoverMore(target) {
  const total = countTotal();
  if (total >= target) return 0;
  const need = Math.min(6, target - total);
  const existing = existingSlugs();
  const t0 = Date.now();
  let suggestions;
  try {
    suggestions = await discoverNewProfessions(existing, need);
  } catch (e) {
    // Single log site for discovery failures — the tick() catch is bypassed
    // because we don't re-throw. Pipeline keeps running.
    log('error', { kind: 'discover', message: `discover: ${e?.message ?? e}` });
    return 0;
  }
  const insert = db.prepare(`
    insert or ignore into professions (slug, name, category, emoji, short_hint, is_generated)
    values (@slug, @name, @category, @emoji, @short_hint, 0)
  `);
  let added = 0;
  for (const p of suggestions) {
    const info = insert.run(p);
    if (info.changes > 0) added++;
  }
  const ms = Date.now() - t0;
  log('discover', {
    message: `requested ${need}, suggested ${suggestions.length}, added ${added}`,
    durationMs: ms,
  });
  state.discoveredCount += added;
  return added;
}

// ── schedule check ───────────────────────────────────────────────────────
function withinSchedule(cfg) {
  if (!cfg.schedule_enabled) return true;
  const h = new Date().getHours();
  const a = cfg.schedule_start_hour;
  const b = cfg.schedule_end_hour;
  return a < b ? (h >= a && h < b) : (h >= a || h < b); // supports wrap-around
}

// ── tick ─────────────────────────────────────────────────────────────────
async function tick() {
  if (!state.running) return;
  state.lastTickAt = new Date().toISOString();
  const cfg = getConfig();

  if (!cfg.enabled) {
    state.running = false;
    log('pause', { message: 'pipeline disabled in config' });
    return;
  }

  if (!withinSchedule(cfg)) {
    log('sleep', { message: `outside schedule window (${cfg.schedule_start_hour}:00–${cfg.schedule_end_hour}:00)` });
    timer = setTimeout(tick, 60_000);
    return;
  }

  try {
    const pending = nextPending();
    if (pending) {
      await generateOne(pending);
    } else if (cfg.auto_discover && countTotal() < cfg.target_catalog_size) {
      await discoverMore(cfg.target_catalog_size);
    } else {
      log('sleep', { message: 'no work to do' });
      state.running = false;
      return;
    }
    state.lastError = null;
  } catch (e) {
    state.failedCount++;
    state.lastError = String(e?.message ?? e);
    log('error', { slug: state.currentSlug, message: state.lastError });
    state.currentSlug = null;
  }

  if (state.running) {
    timer = setTimeout(tick, (cfg.rate_limit_seconds ?? 3) * 1000);
  }
}

// ── public control surface ───────────────────────────────────────────────
export function start() {
  if (state.running) return getStatus();
  // Mirror runtime state into DB config so it survives restarts.
  db.prepare('update pipeline_config set enabled = 1, updated_at = current_timestamp where id = 1').run();
  state.running = true;
  state.startedAt = new Date().toISOString();
  state.lastError = null;
  log('info', { message: 'pipeline started' });
  if (timer) clearTimeout(timer);
  timer = setTimeout(tick, 100);
  return getStatus();
}

export function stop() {
  db.prepare('update pipeline_config set enabled = 0, updated_at = current_timestamp where id = 1').run();
  state.running = false;
  if (timer) { clearTimeout(timer); timer = null; }
  log('info', { message: 'pipeline stopped' });
  return getStatus();
}

export function getStatus() {
  return {
    ...state,
    config: getConfig(),
    pending: countPending(),
    total: countTotal(),
  };
}

export function updateConfig(patch) {
  const allowed = [
    'rate_limit_seconds', 'require_image', 'auto_discover',
    'target_catalog_size', 'schedule_enabled', 'schedule_start_hour', 'schedule_end_hour',
  ];
  const sets = [];
  const params = { id: 1 };
  for (const k of allowed) {
    if (Object.prototype.hasOwnProperty.call(patch, k)) {
      sets.push(`${k} = @${k}`);
      params[k] = typeof patch[k] === 'boolean' ? (patch[k] ? 1 : 0) : patch[k];
    }
  }
  if (sets.length === 0) return getConfig();
  db.prepare(`update pipeline_config set ${sets.join(', ')}, updated_at = current_timestamp where id = @id`).run(params);
  return getConfig();
}

export async function runOnce() {
  if (state.currentSlug) throw new Error('pipeline is already mid-tick');
  const cfg = getConfig();
  const pending = nextPending();
  if (pending) return generateOne(pending);
  if (cfg.auto_discover) {
    await discoverMore(cfg.target_catalog_size);
    const p = nextPending();
    if (p) return generateOne(p);
  }
  throw new Error('nothing to do');
}

export async function discoverOnce(count) {
  return discoverMore(countTotal() + (count ?? 6));
}

export function getLog({ limit = 50, sinceId = 0 } = {}) {
  return db.prepare(`
    select id, ts, kind, slug, message, duration_ms
    from pipeline_log
    where id > ?
    order by id desc
    limit ?
  `).all(sinceId, limit);
}

/** Called from server.js on boot. */
export function autoStartIfEnabled() {
  const cfg = getConfig();
  if (cfg.enabled) {
    console.log('[pipeline] auto-starting (config.enabled=1)');
    start();
  }
}
