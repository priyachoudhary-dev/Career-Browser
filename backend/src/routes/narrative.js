// AI-written personal narrative from a bundle of assessment scores.
//
// POST /api/narrative
// Body:  { scores: { riasec: {...}, bigFive: {...}, ... }, locale?: 'en' | 'hi' }
// Resp:  { narrative: "<~400 words>", model: "gemini-2.5-flash", generatedAt: "<iso>" }
//
// The endpoint is stateless — no user id, no storage. Caching is done client-
// side (the app caches the narrative locally so we don't burn tokens on every
// open of the "You" tab).

import { Router } from 'express';

const ENDPOINT = (model) =>
  `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;

const MODEL = process.env.GEMINI_MODEL || 'gemini-2.5-flash';

export const narrativeRouter = Router();

narrativeRouter.post('/', async (req, res) => {
  try {
    const key = process.env.GEMINI_API_KEY;
    if (!key) return res.status(500).json({ error: 'GEMINI_API_KEY missing' });

    const scores = req.body?.scores;
    if (!scores || typeof scores !== 'object') {
      return res.status(400).json({ error: 'scores object required' });
    }
    const locale = req.body?.locale === 'hi' ? 'Hindi (Devanagari)' : 'English';

    const compact = JSON.stringify(scores).slice(0, 6000);

    const prompt = [
      'You are a kind, encouraging career-discovery counsellor speaking to an Indian school or early-college student.',
      `Write a personal narrative in ${locale}, ~350-450 words, that synthesises the following self-assessment results into a friendly, second-person reflection ("you tend to...").`,
      'Tone: warm, specific, never clinical. Avoid diagnostic language. Avoid medical/psychiatric labels. Speak to strengths first, then growth areas, then 3 concrete next steps.',
      'Structure: 1) a 2-sentence opening that names 2-3 dominant strengths from across the scores, 2) a paragraph on what energises you (interests + values), 3) a paragraph on how you tend to think and decide, 4) a paragraph on persistence and confidence, 5) a "Next 3 steps for you" list of three concrete actions (e.g., specific career families to explore, a habit to try, an assessment to retake in 6 months).',
      'Do NOT mention specific score numbers. Translate them into traits.',
      'Do NOT recommend specific jobs by title — only career families.',
      'End with a single one-line cheer ("You\'ve got this.").',
      'Output plain prose only — no markdown, no headings, no JSON.',
      '',
      'Assessment scores:',
      compact,
    ].join('\n');

    const url = `${ENDPOINT(MODEL)}?key=${key}`;
    const resp = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        contents: [{ parts: [{ text: prompt }] }],
        generationConfig: {
          temperature: 0.85,
          maxOutputTokens: 2048,
          thinkingConfig: { thinkingBudget: 0 },
        },
      }),
    });
    if (!resp.ok) {
      const errText = await resp.text();
      return res.status(502).json({ error: 'gemini failed', detail: errText.slice(0, 400) });
    }
    const data = await resp.json();
    const text = data?.candidates?.[0]?.content?.parts?.[0]?.text?.trim();
    if (!text) {
      return res.status(502).json({ error: 'empty narrative from gemini' });
    }
    res.json({
      narrative: text,
      model: MODEL,
      generatedAt: new Date().toISOString(),
    });
  } catch (e) {
    console.error('[narrative]', e);
    res.status(500).json({ error: e.message || String(e) });
  }
});
