// Saves generated PNG/JPEG bytes to disk and returns a relative URL the
// Flutter app prefixes with API_BASE_URL.
//
// Default location is `./data/posters/<slug>.png` (next to the SQLite DB).
// In production (Fly.io) we set POSTERS_DIR=/data/posters so files land on
// the persistent volume mounted at /data.

import { mkdirSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

// `resolve` passes absolute paths through unchanged and joins relative paths
// onto cwd, so the same line handles both ./data/posters and /data/posters.
const POSTERS_DIR = resolve(process.env.POSTERS_DIR ?? './data/posters');
mkdirSync(POSTERS_DIR, { recursive: true });

/**
 * @param {string} slug      profession slug, used as filename
 * @param {Buffer} bytes     PNG image data
 * @param {string} [suffix]  optional suffix, e.g. `-banner` → `<slug>-banner.png`
 * @returns {string}         relative URL like `/posters/marine-biologist-banner.png`
 */
export function savePoster(slug, bytes, suffix = '') {
  const safe = slug.replace(/[^a-z0-9-]/g, '-');
  const file = `${safe}${suffix}.png`;
  const path = resolve(POSTERS_DIR, file);
  writeFileSync(path, bytes);
  return `/posters/${file}`;
}

export { POSTERS_DIR };
