import { db } from './db.js';
import { SEED_PROFESSIONS } from './seed-data.js';

/**
 * Inserts any seed professions not already in the table. Existing rows are
 * preserved (their generated content stays intact).
 */
export function seedIfEmpty() {
  const insert = db.prepare(`
    insert or ignore into professions (slug, name, category, emoji, short_hint, is_generated)
    values (@slug, @name, @category, @emoji, @short_hint, 0)
  `);

  db.exec('BEGIN');
  let added = 0;
  try {
    for (const r of SEED_PROFESSIONS) {
      const info = insert.run({
        slug: r.slug,
        name: r.name,
        category: r.category,
        emoji: r.emoji ?? null,
        short_hint: r.short_hint ?? null,
      });
      if (info.changes > 0) added++;
    }
    db.exec('COMMIT');
  } catch (e) {
    db.exec('ROLLBACK');
    throw e;
  }

  if (added > 0) {
    console.log(`[seed] inserted ${added} new professions (catalog: ${SEED_PROFESSIONS.length})`);
  } else {
    console.log(`[seed] catalog up-to-date (${SEED_PROFESSIONS.length} professions)`);
  }
}
