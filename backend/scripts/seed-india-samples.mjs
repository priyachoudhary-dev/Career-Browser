// One-shot ops script — populate the structured India-context fields
// (education_path, salary_data, demand_outlook) for a handful of well-known
// professions so the parent agent can verify the UI on a real AVD without
// burning Gemini tokens on the full 353-profession catalog.
//
// Run inside the Fly container:
//   flyctl ssh console -C "node /app/scripts/seed-india-samples.mjs"
//
// Or locally (from backend/):
//   node scripts/seed-india-samples.mjs
//
// Safe to re-run — already-populated samples will be regenerated, not
// duplicated. Failures for individual slugs are logged and skipped; the
// script never aborts mid-batch.

import 'dotenv/config';

import { db } from '../src/db.js';
import { generateAndStoreIndiaContext } from '../src/pipeline.js';

// Cross-category mix of professions a typical Indian student would recognise.
// All present in seed-data.js. Pilot is in Hospitality & Trades; Lawyer
// stands in for "Teacher" (no school-teacher seed exists yet).
const SAMPLE_SLUGS = [
  'software-engineer',
  'doctor',
  'chartered-accountant',
  'civil-engineer',
  'graphic-designer',
  'data-scientist',
  'pilot',
  'lawyer',
];

const THROTTLE_MS = 5000;

async function main() {
  if (!process.env.GEMINI_API_KEY) {
    console.error('[india-samples] GEMINI_API_KEY is not configured. Aborting.');
    process.exit(1);
  }

  const rows = db.prepare(
    `select slug, name, category, what_they_do
     from professions
     where slug in (${SAMPLE_SLUGS.map(() => '?').join(',')})`,
  ).all(...SAMPLE_SLUGS);

  if (rows.length === 0) {
    console.error('[india-samples] No matching profession rows found. Has the seed run?');
    process.exit(1);
  }

  const missing = SAMPLE_SLUGS.filter((s) => !rows.find((r) => r.slug === s));
  if (missing.length) {
    console.warn('[india-samples] missing slugs in catalog (skipped):', missing.join(', '));
  }

  console.log(`[india-samples] generating India context for ${rows.length} professions…`);
  let done = 0;
  let failed = 0;

  for (const row of rows) {
    process.stdout.write(`[india-samples] ${row.slug.padEnd(28)} … `);
    const t0 = Date.now();
    try {
      await generateAndStoreIndiaContext(row);
      done++;
      const ms = Date.now() - t0;
      console.log(`ok (${ms}ms)`);
    } catch (e) {
      failed++;
      console.log(`FAIL — ${e?.message ?? e}`);
    }
    // Throttle to stay inside Gemini quotas — except after the last one.
    if (rows.indexOf(row) < rows.length - 1 && THROTTLE_MS > 0) {
      await new Promise((r) => setTimeout(r, THROTTLE_MS));
    }
  }

  console.log(`[india-samples] done: ${done} succeeded, ${failed} failed.`);
  process.exit(failed === 0 ? 0 : 2);
}

main().catch((e) => {
  console.error('[india-samples] fatal:', e);
  process.exit(1);
});
