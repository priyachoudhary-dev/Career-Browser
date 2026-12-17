// Public theme endpoint. Mobile app hits this on launch to pick up the
// admin-controlled palette/typography/shape tokens.
//
// Cheap to call (single SQLite row, deterministic JSON). Always returns 200
// with a fully-merged config, even if the admin has never touched it.

import { Router } from 'express';

import { db } from '../db.js';
import { DEFAULT_THEME, validateAndMerge } from '../theme.js';

export const themeRouter = Router();

const getRow = db.prepare('select config, updated_at from theme_config where id = 1');

function readActive() {
  const row = getRow.get();
  if (!row?.config) {
    return { theme: DEFAULT_THEME, updated_at: row?.updated_at ?? null };
  }
  try {
    const parsed = JSON.parse(row.config);
    return { theme: validateAndMerge(parsed), updated_at: row.updated_at };
  } catch (e) {
    console.warn('[theme] stored config is corrupt, falling back to defaults:', e?.message);
    return { theme: DEFAULT_THEME, updated_at: row.updated_at };
  }
}

themeRouter.get('/', (_req, res) => {
  res.set('Cache-Control', 'public, max-age=60');
  res.json(readActive());
});

export { readActive };
