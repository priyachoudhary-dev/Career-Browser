// Image generation via Pollinations.ai — free, no API key, no quota.
// Returns deterministic URLs which the Pollinations CDN renders on first
// access and then caches. We store the URLs in the DB; the Flutter app
// loads them directly.

const POLLINATIONS_BASE = 'https://image.pollinations.ai/prompt';

/** Stable hash to seed Pollinations for reproducible images per slug. */
function seedFor(slug, face) {
  let h = 0;
  const s = `${slug}-${face}`;
  for (let i = 0; i < s.length; i++) {
    h = ((h << 5) - h + s.charCodeAt(i)) | 0;
  }
  return Math.abs(h) % 1_000_000;
}

function buildUrl(prompt, { width, height, seed }) {
  const encoded = encodeURIComponent(prompt);
  const params = new URLSearchParams({
    width: String(width),
    height: String(height),
    seed: String(seed),
    nologo: 'true',
    model: 'flux',
  });
  return `${POLLINATIONS_BASE}/${encoded}?${params.toString()}`;
}

export function frontPosterUrl({ slug, name }) {
  const prompt =
    `Cinematic portrait poster of an Indian ${name} at work, ` +
    `dramatic lighting, vibrant colors, professional environment, ` +
    `dignified and aspirational mood, no text, no watermark, photorealistic`;
  return buildUrl(prompt, { width: 768, height: 1024, seed: seedFor(slug, 'front') });
}

export function backPosterUrl({ slug, name }) {
  const prompt =
    `Minimalist flat illustration of ${name} icon scene, ` +
    `single subject, clean pastel background, soft geometric shapes, ` +
    `bold colors, no text, no watermark, vector style`;
  return buildUrl(prompt, { width: 768, height: 1024, seed: seedFor(slug, 'back') });
}
