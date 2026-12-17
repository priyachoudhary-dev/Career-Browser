// POST /api/interests
//
// Body: { "interests": "free text from the student" }
// Response: { matches: [{ slug, name, category, emoji, reason, ... }] }
//
// Only fully-generated professions participate in matching — students can
// never be recommended a profession whose detail page isn't ready.

import { Router } from 'express';

import { db, rowToObject } from '../db.js';
import { matchInterests } from '../gemini.js';

export const interestsRouter = Router();

const catalogStmt = db.prepare(`
  select slug, name, category, emoji, short_hint, poster_front_url,
         what_they_do, responsibilities, is_generated
  from professions
  where is_generated = 1
`);
const oneStmt = db.prepare(`
  select * from professions where slug = ? and is_generated = 1
`);

interestsRouter.post('/', async (req, res) => {
  const interests = String(req.body?.interests ?? '').trim();
  if (interests.length < 6) {
    return res.status(400).json({
      error: 'Tell us a bit more about what you like — at least a sentence.',
    });
  }

  const catalog = catalogStmt.all();
  try {
    const matches = await matchInterests(interests, catalog);
    const enriched = matches
      .map((m) => {
        const row = oneStmt.get(m.slug);
        if (!row) return null;
        return { ...rowToObject(row), reason: m.reason };
      })
      .filter(Boolean);
    res.json({ matches: enriched });
  } catch (e) {
    console.error('[interests]', e);
    res.status(500).json({ error: String(e?.message ?? e) });
  }
});
