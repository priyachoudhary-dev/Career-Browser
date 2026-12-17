// Thin Gemini client. Server-side only — never expose the API key to clients.

import { generateCloudflareImage } from './cloudflare.js';
import { generatePollinationsImage } from './pollinations.js';

const TEXT_MODEL  = process.env.GEMINI_MODEL       || 'gemini-2.5-flash';
const IMAGE_MODEL = process.env.GEMINI_IMAGE_MODEL || 'gemini-2.5-flash-image';

// Image provider — default is the cheapest available.
//   'cloudflare'   FLUX.1 Schnell on CF Workers AI. ~230 free images/day, then $0.0008/image. (default)
//   'gemini'       Gemini 2.5 Flash Image. ~$0.039/image.
//   'pollinations' Pollinations.ai. Moved to paid/queued tier in 2026.
//   'none'         Skip image generation entirely.
const IMAGE_PROVIDER = (process.env.IMAGE_PROVIDER || 'cloudflare').toLowerCase();

const ENDPOINT = (model) =>
  `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;

function key() {
  const k = process.env.GEMINI_API_KEY;
  if (!k) throw new Error('GEMINI_API_KEY is not configured (backend/.env)');
  return k;
}

// ──────────────────────────────────────────────────────────────────────────
// Text generation
// ──────────────────────────────────────────────────────────────────────────

async function generateJson(prompt, {
  temperature = 0.8,
  maxOutputTokens = 16384,
  retries = 2,
  responseSchema = null,
} = {}) {
  const url = `${ENDPOINT(TEXT_MODEL)}?key=${key()}`;
  let lastErr;
  for (let attempt = 0; attempt <= retries; attempt++) {
    // Slight temperature drift on retries to coax different output.
    const temp = attempt === 0 ? temperature : Math.max(0.3, temperature - 0.2 * attempt);
    const generationConfig = {
      responseMimeType: 'application/json',
      temperature: temp,
      maxOutputTokens,
      // CRITICAL: Gemini 2.5 Flash has "thinking" enabled by default. Thinking
      // tokens count against maxOutputTokens and routinely consume 1000–2000
      // tokens BEFORE any JSON is emitted, causing mid-string truncation of
      // structured output. Disable thinking for JSON gens — we don't need it
      // and it makes responses both faster and reliably complete.
      thinkingConfig: { thinkingBudget: 0 },
    };
    if (responseSchema) generationConfig.responseSchema = responseSchema;

    const resp = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        contents: [{ parts: [{ text: prompt }] }],
        generationConfig,
      }),
    });
    if (!resp.ok) {
      throw new Error(`Gemini ${resp.status}: ${await resp.text()}`);
    }
    const data = await resp.json();
    const candidate = data?.candidates?.[0];
    const finishReason = candidate?.finishReason;
    const text = candidate?.content?.parts?.[0]?.text;
    if (!text) {
      throw new Error(
        `Gemini returned no text. finishReason=${finishReason}. ` +
        `Full: ${JSON.stringify(data).slice(0, 500)}`,
      );
    }
    if (finishReason && finishReason !== 'STOP') {
      // MAX_TOKENS, SAFETY, RECITATION etc. — output is almost certainly
      // truncated or unusable. Skip parsing and retry with a bigger budget.
      console.warn(
        `[gemini] non-STOP finishReason=${finishReason} (attempt ${attempt + 1}/${retries + 1}); ` +
        `text length=${text.length}. Retrying with larger budget.`,
      );
      maxOutputTokens = Math.min(maxOutputTokens * 2, 32768);
      lastErr = new Error(`Gemini truncated output (finishReason=${finishReason})`);
      if (attempt < retries) continue;
      throw lastErr;
    }
    try {
      return parseJsonLoose(text);
    } catch (e) {
      lastErr = e;
      console.warn(
        `[gemini] JSON parse failed (attempt ${attempt + 1}/${retries + 1}): ${e.message} ` +
        `[finishReason=${finishReason}, text length=${text.length}]`,
      );
      if (attempt < retries) continue;
    }
  }
  throw lastErr;
}

/**
 * Try increasingly aggressive repair strategies before JSON.parse.
 * Handles: code fences, BOM, smart quotes, trailing commas, raw newlines
 * inside string values, stray prose after the final `}`.
 */
function parseJsonLoose(text) {
  const candidates = [];

  let t = text;
  if (t.charCodeAt(0) === 0xFEFF) t = t.slice(1);             // BOM
  t = t.replace(/^```(?:json|JSON)?\s*\n?/, '').replace(/\n?```\s*$/, '').trim();
  candidates.push(t);

  // Smart quotes → straight quotes
  const noSmartQuotes = t
    .replace(/[\u201C\u201D]/g, '"')
    .replace(/[\u2018\u2019]/g, "'");
  candidates.push(noSmartQuotes);

  // Strip trailing commas before } or ]
  const noTrailingCommas = noSmartQuotes.replace(/,(\s*[}\]])/g, '$1');
  candidates.push(noTrailingCommas);

  // Escape raw newlines/tabs/CR inside string literals. Manual scan to avoid
  // catastrophic regex backtracking on long or malformed input.
  const escapedStrings = escapeRawWhitespaceInStrings(noTrailingCommas);
  candidates.push(escapedStrings);

  // Truncate to last balanced `}` — handles trailing prose / partial output.
  const truncated = truncateToLastBalanced(escapedStrings);
  if (truncated) candidates.push(truncated);

  let lastErr;
  for (const c of candidates) {
    try { return JSON.parse(c); } catch (e) { lastErr = e; }
  }
  console.error('[gemini] All JSON repairs failed. First 400 of raw:', text.slice(0, 400));
  console.error('[gemini] Last 400 of raw:', text.slice(-400));
  throw lastErr;
}

/**
 * Linear scan that escapes raw CR/LF/TAB inside string literals.
 * Tolerates unterminated strings (returns text unchanged in that case).
 */
function escapeRawWhitespaceInStrings(text) {
  let out = '';
  let inStr = false;
  let esc = false;
  for (let i = 0; i < text.length; i++) {
    const ch = text[i];
    if (inStr) {
      if (esc) { out += ch; esc = false; continue; }
      if (ch === '\\') { out += ch; esc = true; continue; }
      if (ch === '"') { out += ch; inStr = false; continue; }
      if (ch === '\n') { out += '\\n'; continue; }
      if (ch === '\r') { out += '\\r'; continue; }
      if (ch === '\t') { out += '\\t'; continue; }
      out += ch;
    } else {
      if (ch === '"') { inStr = true; out += ch; continue; }
      out += ch;
    }
  }
  return out;
}

/** Find the index of the matching closing brace for the first `{` and return up to that. */
function truncateToLastBalanced(text) {
  const start = text.indexOf('{');
  if (start < 0) return null;
  let depth = 0;
  let inStr = false;
  let esc = false;
  for (let i = start; i < text.length; i++) {
    const ch = text[i];
    if (inStr) {
      if (esc) esc = false;
      else if (ch === '\\') esc = true;
      else if (ch === '"') inStr = false;
    } else {
      if (ch === '"') inStr = true;
      else if (ch === '{') depth++;
      else if (ch === '}') {
        depth--;
        if (depth === 0) return text.slice(start, i + 1);
      }
    }
  }
  return null;
}

export async function generateProfessionContent({ name, category }) {
  const prompt = `You are a career counselor helping Indian students explore professions.

Generate a detailed, honest, India-aware profile for the profession: "${name}" (category: ${category}).

Return ONLY valid JSON matching this exact schema (no markdown wrapper, no commentary):

{
  "tagline": "single sentence, max 16 words, no trailing period",
  "what_they_do": "1 short paragraph (3-4 sentences) describing the core work, suitable for the back of a flashcard.",
  "responsibilities": ["5-6 short bullets, each 4-8 words, of high-level day-to-day responsibilities"],
  "overview": "Markdown. 3 short paragraphs. What this person does, where they work, why it matters in India today.",
  "day_in_life": "Markdown. 2-3 paragraphs describing a realistic typical day with concrete activities, environments, people they interact with.",
  "skills_needed": ["6 to 8 short skill names — mix of technical and human skills"],
  "education_path": "Markdown. India-specific path: Class 10 / 12 stream, undergraduate degree, entrance exams (JEE, NEET, CLAT, CA Foundation, UPSC, etc. — pick the right ones), postgraduate options, certifications. Mention 2-3 specific Indian institutes by name.",
  "salary_range_india": "Markdown. Realistic Indian ranges. Entry (0-2 yrs), mid (3-7 yrs), senior (10+ yrs), in INR. Note variability between metro and tier-2 cities.",
  "growth_trajectory": "Markdown. 1-2 paragraphs on realistic career progression over 5, 10, 20 years. Mention specialization options.",
  "myths_vs_reality": "Markdown. List 3 common myths students believe, each followed by the honest reality.",
  "good_fit_if": ["4-5 personality traits or interests, each 3-6 words"],
  "not_great_if": ["3-4 anti-traits, each 3-6 words"],
  "related_professions": ["4-5 adjacent profession names a curious student should also explore"],
  "video_search_queries": ["3 YouTube search queries for 'day in the life' or 'how to become' videos — Indian context preferred"]
}

Rules:
- Use Indian rupees, Indian institutes, Indian career paths.
- Be honest and grounded, not promotional.
- Avoid jargon; explain clearly to a 15-year-old.
- Do not stereotype gender, region, or community.
- Output must be a single valid JSON object. No prose around it.`;

  return generateJson(prompt);
}

// ──────────────────────────────────────────────────────────────────────────
// India context (structured education path + salary + demand outlook)
// ──────────────────────────────────────────────────────────────────────────

const INDIA_CONTEXT_SCHEMA = {
  type: 'OBJECT',
  properties: {
    education_path: {
      type: 'OBJECT',
      properties: {
        summary: { type: 'STRING' },
        stages: {
          type: 'ARRAY',
          items: {
            type: 'OBJECT',
            properties: {
              level:  { type: 'STRING' },
              detail: { type: 'STRING' },
              exams:  { type: 'ARRAY', items: { type: 'STRING' } },
            },
            required: ['level', 'detail'],
            propertyOrdering: ['level', 'detail', 'exams'],
          },
        },
      },
      required: ['summary', 'stages'],
      propertyOrdering: ['summary', 'stages'],
    },
    salary_data: {
      type: 'OBJECT',
      properties: {
        currency:      { type: 'STRING' },
        entry_annual:  { type: 'INTEGER' },
        mid_annual:    { type: 'INTEGER' },
        senior_annual: { type: 'INTEGER' },
        notes:         { type: 'STRING' },
        top_cities:    { type: 'ARRAY', items: { type: 'STRING' } },
      },
      required: ['currency', 'entry_annual', 'mid_annual', 'senior_annual'],
      propertyOrdering: ['currency', 'entry_annual', 'mid_annual', 'senior_annual', 'notes', 'top_cities'],
    },
    demand_outlook: {
      type: 'OBJECT',
      properties: {
        trend:             { type: 'STRING', enum: ['growing', 'stable', 'declining'] },
        growth_rate_label: { type: 'STRING', enum: ['high', 'moderate', 'low'] },
        summary:           { type: 'STRING' },
        drivers:           { type: 'ARRAY', items: { type: 'STRING' } },
        risks:             { type: 'ARRAY', items: { type: 'STRING' } },
      },
      required: ['trend', 'growth_rate_label', 'summary'],
      propertyOrdering: ['trend', 'growth_rate_label', 'summary', 'drivers', 'risks'],
    },
  },
  required: ['education_path', 'salary_data', 'demand_outlook'],
  propertyOrdering: ['education_path', 'salary_data', 'demand_outlook'],
};

/**
 * Generate Indian-context structured content for a profession:
 *   - education_path  : ladder from 10th → first job, with entrance exams
 *   - salary_data     : INR entry / mid / senior annual + top hiring cities
 *   - demand_outlook  : growing/stable/declining + drivers + risks
 *
 * Lower temperature than the marketing-y profile generator — we want grounded,
 * factual content based on Indian benchmarks.
 *
 * @param {{name:string, category:string, what_they_do?:string}} args
 * @returns {Promise<{education_path:object, salary_data:object, demand_outlook:object}>}
 */
export async function generateIndiaContext({ name, category, what_they_do = '' }) {
  const prompt = `You are a careers advisor with deep knowledge of the Indian education system, Indian salary benchmarks (in ₹ INR), Indian entrance exams (JEE, NEET, CUET, CLAT, NDA, CAT, GATE, UPSC, CA Foundation, etc.), and the Indian job market.

Be specific about Indian context. Never invent companies that don't exist in India. Salary numbers must be in INR — base your estimates on Glassdoor India / Payscale India / Naukri / AmbitionBox averages, not US figures. Use ₹ rupees, not dollars.

Generate structured India-context for this profession:
Name: ${name}
Category: ${category}
${what_they_do ? `What they do: ${what_they_do}` : ''}

Return ONLY a single valid JSON object (no markdown, no commentary) matching this exact schema:

{
  "education_path": {
    "summary": "1-2 sentence overview of the typical Indian education ladder for this profession.",
    "stages": [
      { "level": "10th",          "detail": "What stream / subjects / scores matter at the SSC / CBSE / ICSE / state board level. Be specific about subjects (e.g. Maths, Science, English)." },
      { "level": "11th-12th",     "detail": "Stream choice (Science PCM / PCB / Commerce / Arts / Humanities) and what to aim for percentage-wise." },
      { "level": "Entrance exam", "detail": "Specific Indian entrance exam(s). Mention only real exams.", "exams": ["JEE Main", "..."] },
      { "level": "Degree",        "detail": "Specific undergraduate degree(s) and typical duration. Mention AICTE/UGC/MCI/BCI accreditation if relevant." },
      { "level": "Optional postgrad", "detail": "Specialisation or PG options — MBA, MS, M.Tech, PG diploma, etc. Skip if not common." },
      { "level": "First job",     "detail": "How students typically land their first role — campus placements, articleship, internships, government postings, off-campus drives, freelancing." }
    ]
  },
  "salary_data": {
    "currency": "INR",
    "entry_annual":  600000,
    "mid_annual":    1500000,
    "senior_annual": 3500000,
    "notes": "Optional 1-2 sentences on what swings these numbers (top vs Tier-2 employer, metro vs tier-2 city, govt vs private, freelance vs employed).",
    "top_cities": ["Bengaluru", "Mumbai", "..."]
  },
  "demand_outlook": {
    "trend": "growing" | "stable" | "declining",
    "growth_rate_label": "high" | "moderate" | "low",
    "summary": "1-2 sentence honest read of the demand picture in India today.",
    "drivers": ["Short phrases — 2 to 4 reasons demand is what it is."],
    "risks":   ["Short phrases — 1 to 3 honest risks or headwinds. Use [] if none."]
  }
}

Rules:
- Stages: include only stages that genuinely apply. If postgrad isn't typical, still include the entry but say "Optional — most enter the workforce after the undergraduate degree." Keep the stages array between 4 and 6 entries.
- exams: omit the key entirely if the stage doesn't need an entrance exam. Don't invent fake exams.
- Salaries: integers in rupees per year (not lakhs). Entry = 0-2 yrs, mid = ~5 yrs, senior = 10+ yrs. Choose numbers consistent with Indian medians for this profession in 2025-26. Top performers can be 2-3x; the notes field can mention that.
- top_cities: 3-6 actual Indian metros / hiring hubs (Bengaluru, Hyderabad, Mumbai, Pune, Delhi NCR, Gurugram, Chennai, Kolkata, Ahmedabad, etc.). Use the city the profession actually concentrates in.
- demand_outlook.trend: pick the single best label. Don't hedge.
- drivers/risks: short phrases, not paragraphs. 3-6 words each ideally.
- Output must be a single valid JSON object. No prose around it.`;

  return generateJson(prompt, {
    temperature: 0.5,
    maxOutputTokens: 4096,
    responseSchema: INDIA_CONTEXT_SCHEMA,
  });
}

// ──────────────────────────────────────────────────────────────────────────
// Interest matching
// ──────────────────────────────────────────────────────────────────────────
export async function matchInterests(interests, catalog) {
  const lite = catalog.map((p) => ({
    slug: p.slug, name: p.name, category: p.category, hint: p.short_hint ?? '',
  }));

  const prompt = `You are a career counselor for Indian students.

A student has written about their interests, hobbies, and what they enjoy:

---
${interests}
---

From this catalog of professions, pick the 6 BEST matches for this student. Consider their stated interests, implied skills, and personality clues. Order best-first.

For each match, give a 1-sentence reason (max 22 words) explaining WHY this profession fits THEM specifically — referring to something they mentioned.

Catalog (JSON):
${JSON.stringify(lite)}

Return ONLY valid JSON in this exact shape:

{
  "matches": [
    { "slug": "...", "reason": "..." }
  ]
}

The slug MUST come from the catalog above. Do not invent new ones.`;

  const result = await generateJson(prompt, { temperature: 0.5, maxOutputTokens: 2048 });
  const matches = Array.isArray(result?.matches) ? result.matches : [];
  const validSlugs = new Set(catalog.map((p) => p.slug));
  return matches
    .filter((m) => m && validSlugs.has(m.slug))
    .slice(0, 8)
    .map((m) => ({ slug: m.slug, reason: String(m.reason ?? '').trim() }));
}

// ──────────────────────────────────────────────────────────────────────────
// Profession discovery (auto-pilot)
// ──────────────────────────────────────────────────────────────────────────
const ALLOWED_CATEGORIES = [
  'Healthcare', 'Engineering & Tech', 'Sciences', 'Creative & Media',
  'Business & Finance', 'Public Service & Law', 'Hospitality & Trades',
  'Environment & Agriculture', 'Emerging',
];

/**
 * Ask Gemini for new profession ideas not already in the catalog.
 *
 * @param {string[]} existingSlugs
 * @param {number} count
 * @returns {Promise<Array<{slug,name,category,emoji,short_hint}>>}
 */
export async function discoverNewProfessions(existingSlugs, count = 6) {
  const prompt = `You are building a catalog of professions for Indian students to explore.

Suggest ${count} new professions to add to the catalog. Aim for diversity across industries and include some that students rarely hear about (especially first-generation students).

Constraints:
- Real, viable careers (not made up)
- Clear education paths in India
- Mix familiar and unfamiliar
- Avoid duplicates of these existing slugs:
${existingSlugs.map((s) => `  - ${s}`).join('\n')}

Use only these categories (pick the best fit):
${ALLOWED_CATEGORIES.map((c) => `  - ${c}`).join('\n')}

Return ONLY a single valid JSON object (RFC 8259). No markdown wrapper, no commentary, no trailing prose. Use double quotes for all keys and string values. Escape any internal double quotes with backslash. Do not use trailing commas. Keep "short_hint" to one short sentence with no embedded line breaks or quotes.

Schema:

{
  "professions": [
    {
      "slug": "kebab-case-name",
      "name": "Display Name",
      "category": "<from allowed list>",
      "emoji": "🎯",
      "short_hint": "Single sentence, max 14 words, no trailing period."
    }
  ]
}`;

  const result = await generateJson(prompt, {
    temperature: 0.85,
    maxOutputTokens: 4096,
    responseSchema: {
      type: 'OBJECT',
      properties: {
        professions: {
          type: 'ARRAY',
          items: {
            type: 'OBJECT',
            properties: {
              slug:       { type: 'STRING' },
              name:       { type: 'STRING' },
              category:   { type: 'STRING', enum: ALLOWED_CATEGORIES },
              emoji:      { type: 'STRING' },
              short_hint: { type: 'STRING' },
            },
            required: ['slug', 'name', 'category', 'emoji', 'short_hint'],
            propertyOrdering: ['slug', 'name', 'category', 'emoji', 'short_hint'],
          },
        },
      },
      required: ['professions'],
    },
  });
  const list = Array.isArray(result?.professions) ? result.professions : [];
  const seen = new Set(existingSlugs);
  const cleaned = [];
  for (const p of list) {
    if (!p?.slug || !p?.name || !p?.category) continue;
    const slug = String(p.slug).toLowerCase().replace(/[^a-z0-9-]+/g, '-').replace(/^-+|-+$/g, '');
    if (!slug || seen.has(slug)) continue;
    if (!ALLOWED_CATEGORIES.includes(p.category)) continue;
    seen.add(slug);
    cleaned.push({
      slug,
      name: String(p.name).trim(),
      category: p.category,
      emoji: String(p.emoji ?? '✨').trim(),
      short_hint: String(p.short_hint ?? '').trim(),
    });
  }
  return cleaned.slice(0, count);
}

// ──────────────────────────────────────────────────────────────────────────
// Image generation (Gemini 2.5 Flash Image)
// ──────────────────────────────────────────────────────────────────────────

/**
 * Generate an image. Dispatches to the configured provider.
 *
 * Set `IMAGE_PROVIDER=pollinations` (default, FREE) or `IMAGE_PROVIDER=gemini`
 * in the backend env to choose. Pollinations is recommended for cost control —
 * it produces good Pixar-style output via the flux model at zero cost.
 *
 * @param {string} prompt
 * @param {object} [opts]
 * @param {'1:1'|'3:4'|'4:3'|'9:16'|'16:9'|'21:9'|'2:3'|'3:2'} [opts.aspectRatio]
 * @returns {Promise<Buffer>} image bytes (PNG or JPEG depending on provider)
 */
export async function generateImage(prompt, opts = {}) {
  switch (IMAGE_PROVIDER) {
    case 'none':
      return null;
    case 'gemini':
      return generateGeminiImage(prompt, opts);
    case 'pollinations':
      return generatePollinationsImage(prompt, opts);
    case 'cloudflare':
    default:
      return generateCloudflareImage(prompt, opts);
  }
}

async function generateGeminiImage(prompt, { aspectRatio = '1:1' } = {}) {
  const url = `${ENDPOINT(IMAGE_MODEL)}?key=${key()}`;
  const generationConfig = { responseModalities: ['IMAGE'] };
  if (aspectRatio && aspectRatio !== '1:1') {
    generationConfig.imageConfig = { aspectRatio };
  }
  const resp = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      contents: [{ parts: [{ text: prompt }] }],
      generationConfig,
    }),
  });
  if (!resp.ok) {
    throw new Error(`Gemini image ${resp.status}: ${await resp.text()}`);
  }
  const data = await resp.json();
  const parts = data?.candidates?.[0]?.content?.parts ?? [];
  const imgPart = parts.find((p) => p?.inlineData?.data);
  if (!imgPart) {
    throw new Error(`Gemini image returned no inlineData. Full: ${JSON.stringify(data).slice(0, 500)}`);
  }
  return Buffer.from(imgPart.inlineData.data, 'base64');
}

const NO_TEXT_CLAUSE =
  'Strictly NO embedded text of any kind: no captions, no labels, no signs, no logos, ' +
  'no watermarks, no name tags, no overlays, no UI, no readable letters or numbers anywhere ' +
  'in the frame, not even on clothing, equipment, or backgrounds.';

const PIXAR_STYLE =
  'Disney / Pixar 3D animated film style. Charming, expressive, family-friendly. ' +
  'Stylized characters with slightly exaggerated, appealing proportions, warm skin tones, ' +
  'subsurface scattering, soft volumetric lighting with rim light, vibrant saturated palette. ' +
  'Hand-crafted CGI quality (RenderMan / Octane render look): detailed fabric weave, hair strands, ' +
  'wood grain, painted surfaces, ambient occlusion, depth of field. ' +
  'Wholesome and aspirational, NOT photorealistic.';

/** Portrait poster used as the swipe-deck card front. */
export function buildPosterPrompt({ name, category }) {
  return (
    `${PIXAR_STYLE} ` +
    `Vertical 3:4 character portrait of a charming Indian ${name} (${category}) at work. ` +
    `The character is the hero of the frame, upper-middle composition, slightly turned toward camera ` +
    `with a confident gentle expression and big expressive eyes. ` +
    `Their stylized workplace fills the surrounding space with playful, recognizable props and equipment ` +
    `relevant to the profession (rendered in the same Pixar style). ` +
    `Warm cinematic key light plus golden rim light, soft pastel atmosphere, bokeh background. ` +
    NO_TEXT_CLAUSE
  );
}

/**
 * Wide cinematic banner that emphasizes the WORKPLACE.
 * Used as the hero image on the profession detail page.
 */
export function buildDetailBannerPrompt({ name, category }) {
  return (
    `${PIXAR_STYLE} ` +
    `Ultra-wide 16:9 cinematic establishing shot of an Indian ${name}'s (${category}) workplace. ` +
    `The colorful, charmingly detailed ENVIRONMENT is the hero — stylized but instantly recognizable ` +
    `tools, instruments, equipment, machinery, workstations, surfaces, materials, props, signage shapes ` +
    `(illegible), with rich foreground / midground / background depth. ` +
    `One or two Pixar-style character workers may be present mid-task but are clearly secondary to the space. ` +
    `Vibrant warm palette, soft golden hour lighting, gentle atmospheric haze, painterly sky if visible outside. ` +
    `Polished animation-studio establishing shot quality, full-bleed composition filling the entire 16:9 frame. ` +
    NO_TEXT_CLAUSE
  );
}

// ──────────────────────────────────────────────────────────────────────────
// Optional YouTube
// ──────────────────────────────────────────────────────────────────────────
export async function fetchYouTubeVideos(queries) {
  const k = process.env.YOUTUBE_API_KEY;
  if (!k) return [];
  const videos = [];
  const seen = new Set();
  for (const q of (queries ?? []).slice(0, 3)) {
    try {
      const url =
        `https://www.googleapis.com/youtube/v3/search?part=snippet&maxResults=2` +
        `&type=video&safeSearch=moderate&relevanceLanguage=en&q=${encodeURIComponent(q)}&key=${k}`;
      const r = await fetch(url);
      if (!r.ok) continue;
      const j = await r.json();
      for (const item of j.items ?? []) {
        const id = item?.id?.videoId;
        if (!id || seen.has(id)) continue;
        seen.add(id);
        videos.push({
          videoId: id,
          title: item?.snippet?.title ?? '',
          thumbnailUrl: item?.snippet?.thumbnails?.medium?.url ??
            item?.snippet?.thumbnails?.default?.url ?? '',
          channelTitle: item?.snippet?.channelTitle ?? '',
        });
      }
    } catch (e) {
      console.warn('[youtube] query failed:', q, e?.message);
    }
  }
  return videos.slice(0, 6);
}
