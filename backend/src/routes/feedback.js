// In-app feedback collection. Lightweight: free-text + optional category +
// optional contact email + device meta. Stored in SQLite so the admin can
// triage from /admin in a future pass.

import { Router } from 'express';

import { db } from '../db.js';

db.exec(`
  create table if not exists feedback (
    id           integer primary key autoincrement,
    kind         text,                -- "bug" | "idea" | "career-request" | "other"
    body         text not null,
    contact      text,                -- optional email/phone the user typed
    device_meta  text,                -- JSON: platform, version, locale
    created_at   datetime default current_timestamp
  )
`);

const insert = db.prepare(`
  insert into feedback (kind, body, contact, device_meta)
  values (?, ?, ?, ?)
`);

export const feedbackRouter = Router();

feedbackRouter.post('/', (req, res) => {
  const b = req.body || {};
  const body = String(b.body ?? '').trim();
  if (!body) return res.status(400).json({ error: 'body is required' });
  if (body.length > 4000) {
    return res.status(400).json({ error: 'body too long (max 4000 chars)' });
  }
  const kind = ['bug', 'idea', 'career-request', 'other'].includes(b.kind)
    ? b.kind
    : 'other';
  const contact = b.contact ? String(b.contact).slice(0, 200) : null;
  const deviceMeta = b.deviceMeta ? JSON.stringify(b.deviceMeta).slice(0, 2000) : null;
  const info = insert.run(kind, body, contact, deviceMeta);
  res.json({ ok: true, id: info.lastInsertRowid });
});
