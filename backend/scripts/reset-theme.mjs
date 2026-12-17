// One-shot ops script — resets the active theme override so the backend
// starts serving DEFAULT_THEME from theme.js again.
//
// Run inside the container with `node scripts/reset-theme.mjs`.

import { DatabaseSync } from 'node:sqlite';

const dbPath = process.env.DB_PATH || '/data/career.db';
const db = new DatabaseSync(dbPath);

db.prepare('update theme_config set config = NULL where id = 1').run();

const row = db.prepare(
  'select id, length(config) as cfg_len, updated_at from theme_config',
).get();

console.log('theme override reset:', row);
