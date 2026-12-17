// SQLite via Node's built-in `node:sqlite` module (Node 22.5+, stable in 24).
// Zero native deps — no C++ toolchain required.

import { DatabaseSync } from 'node:sqlite';
import { mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';

// `resolve` passes absolute paths through unchanged and joins relative paths
// onto cwd. Local dev uses ./data/career.db; production (Fly.io) sets
// DB_PATH=/data/career.db so the file lives on the mounted volume.
const dbPath = resolve(process.env.DB_PATH ?? './data/career.db');
mkdirSync(dirname(dbPath), { recursive: true });

export const db = new DatabaseSync(dbPath);
db.exec('PRAGMA journal_mode = WAL;');
db.exec('PRAGMA foreign_keys = ON;');

// Make `node:sqlite` behave like better-sqlite3: tolerate bind objects that
// contain keys not referenced in the SQL statement.
const _origPrepare = db.prepare.bind(db);
db.prepare = (sql) => {
  const stmt = _origPrepare(sql);
  try { stmt.setAllowUnknownNamedParameters(true); } catch { /* older Node */ }
  return stmt;
};

db.exec(`
  create table if not exists professions (
    slug                  text primary key,
    name                  text not null,
    category              text not null,
    emoji                 text,
    short_hint            text,

    -- Card faces:
    poster_front_url      text,  -- portrait card poster (used on swipe deck)
    poster_back_url       text,  -- (deprecated, unused)
    banner_url            text,  -- wide cinematic banner for the detail page
    what_they_do          text,
    responsibilities      text,  -- JSON array

    -- Full detail page:
    tagline               text,
    overview              text,
    day_in_life           text,
    skills_needed         text,  -- JSON array
    education_path        text,
    salary_range_india    text,
    growth_trajectory     text,
    myths_vs_reality      text,
    good_fit_if           text,  -- JSON array
    not_great_if          text,  -- JSON array
    related_professions   text,  -- JSON array
    videos                text,  -- JSON array

    is_generated          integer not null default 0,
    created_at            text not null default current_timestamp,
    updated_at            text not null default current_timestamp
  );

  create index if not exists professions_category_idx on professions(category);
  create index if not exists professions_generated_idx on professions(is_generated);


  create table if not exists pipeline_config (
    id                        integer primary key check (id = 1),
    enabled                   integer not null default 0,
    rate_limit_seconds        integer not null default 3,
    require_image             integer not null default 0,
    auto_discover             integer not null default 0,
    target_catalog_size       integer not null default 120,
    schedule_enabled          integer not null default 0,
    schedule_start_hour       integer not null default 9,
    schedule_end_hour         integer not null default 21,
    updated_at                text not null default current_timestamp
  );

  insert or ignore into pipeline_config (id) values (1);

  create table if not exists pipeline_log (
    id          integer primary key autoincrement,
    ts          text not null default current_timestamp,
    kind        text not null,           -- 'info' | 'generate' | 'discover' | 'error' | 'pause' | 'sleep'
    slug        text,
    message     text,
    duration_ms integer
  );

  create index if not exists pipeline_log_ts_idx on pipeline_log(ts);

  -- Single-row JSON document holding the app theme served to mobile clients.
  -- Schema lives in src/theme.js. NULL config means "use bundled defaults".
  create table if not exists theme_config (
    id          integer primary key check (id = 1),
    config      text,
    updated_at  text not null default current_timestamp
  );

  insert or ignore into theme_config (id, config) values (1, null);
`);

// Lightweight migration: add columns that may be missing on older databases.
{
  const cols = new Set(
    db.prepare('pragma table_info(professions)').all().map((c) => c.name),
  );
  if (!cols.has('banner_url')) {
    db.exec('alter table professions add column banner_url text');
    console.log('[db] migrated: added banner_url column');
  }
  // India-context fields (Agent F). All store JSON strings, NULL when unset.
  // They are independent of the legacy markdown `education_path` /
  // `salary_range_india` columns above — those stay; these add structured data.
  if (!cols.has('india_education_path')) {
    db.exec('alter table professions add column india_education_path text');
    console.log('[db] migrated: added india_education_path column');
  }
  if (!cols.has('india_salary_data')) {
    db.exec('alter table professions add column india_salary_data text');
    console.log('[db] migrated: added india_salary_data column');
  }
  if (!cols.has('india_demand_outlook')) {
    db.exec('alter table professions add column india_demand_outlook text');
    console.log('[db] migrated: added india_demand_outlook column');
  }
}

const jsonFields = new Set([
  'responsibilities',
  'skills_needed',
  'good_fit_if',
  'not_great_if',
  'related_professions',
  'videos',
  'india_education_path',
  'india_salary_data',
  'india_demand_outlook',
]);

/** Convert a raw DB row to a JS object with parsed JSON and a real boolean. */
export function rowToObject(row) {
  if (!row) return null;
  const out = { ...row };
  for (const k of jsonFields) {
    if (out[k] != null) {
      try { out[k] = JSON.parse(out[k]); } catch { /* leave as-is */ }
    }
  }
  out.is_generated = !!out.is_generated;
  return out;
}

/** Encode JS object for SQLite: stringify JSON, coerce booleans to 0/1. */
export function encodeRow(obj) {
  const out = { ...obj };
  for (const k of jsonFields) {
    if (out[k] != null && typeof out[k] !== 'string') {
      out[k] = JSON.stringify(out[k]);
    }
  }
  if (typeof out.is_generated === 'boolean') {
    out.is_generated = out.is_generated ? 1 : 0;
  }
  // node:sqlite does not bind `undefined` — convert to null.
  for (const k of Object.keys(out)) {
    if (out[k] === undefined) out[k] = null;
  }
  return out;
}
