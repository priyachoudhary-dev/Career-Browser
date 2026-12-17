// Image generation via Pollinations.ai.
//
// Uses the OpenAI-compatible POST endpoint (gen.pollinations.ai/v1/images/generations)
// instead of the GET /image/{prompt} endpoint. The POST form takes the prompt in the
// JSON body, which avoids the URL-length issues that triggered FLUX "negative dimension"
// errors when our long Pixar-style prompts overflowed the GET path.
//
// API key (sk_…) is sent via `Authorization: Bearer …`. Get one at enter.pollinations.ai.

const ENDPOINT = 'https://gen.pollinations.ai/v1/images/generations';
const MODEL = process.env.POLLINATIONS_MODEL || 'flux';
const API_KEY = process.env.POLLINATIONS_API_KEY || '';

function sizeFor(aspectRatio) {
  switch (aspectRatio) {
    case '3:4':  return '768x1024';
    case '4:3':  return '1024x768';
    case '9:16': return '720x1280';
    case '16:9': return '1280x720';
    case '21:9': return '1536x656';
    default:     return '1024x1024';
  }
}

/**
 * @param {string} prompt
 * @param {object} [opts]
 * @param {string} [opts.aspectRatio]
 * @returns {Promise<Buffer>} JPEG / PNG bytes
 */
export async function generatePollinationsImage(prompt, { aspectRatio = '1:1' } = {}) {
  if (!API_KEY) {
    throw new Error(
      'Pollinations provider selected but POLLINATIONS_API_KEY is not set. ' +
      'Get a free key at https://enter.pollinations.ai',
    );
  }

  // `quality: 'low'` significantly reduces pollen cost (~50%) while still
  // producing acceptable Pixar-style output for card art and banners.
  const body = {
    model: MODEL,
    prompt: prompt.slice(0, 4000),
    n: 1,
    size: sizeFor(aspectRatio),
    response_format: 'b64_json',
    quality: process.env.POLLINATIONS_QUALITY || 'low',
  };

  const RETRYABLE = new Set([408, 425, 429, 500, 502, 503, 504]);
  const MAX_ATTEMPTS = 3;
  let lastErr = null;

  for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
    try {
      const resp = await fetch(ENDPOINT, {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${API_KEY}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(body),
        signal: AbortSignal.timeout(120_000),
      });

      if (!resp.ok) {
        const text = await resp.text().catch(() => '');
        const err = new Error(`Pollinations ${resp.status}: ${text.slice(0, 300)}`);
        err.status = resp.status;
        if (RETRYABLE.has(resp.status) && attempt < MAX_ATTEMPTS) {
          lastErr = err;
          await sleep(backoffMs(attempt));
          continue;
        }
        throw err;
      }

      const data = await resp.json();
      const b64 = data?.data?.[0]?.b64_json;
      const url = data?.data?.[0]?.url;

      if (b64) {
        const buffer = Buffer.from(b64, 'base64');
        if (buffer.length < 1024) {
          throw new Error(`Pollinations returned tiny image (${buffer.length} bytes)`);
        }
        return buffer;
      }
      if (url) {
        // Fall back to downloading the URL if Pollinations returned one instead of b64.
        const imgResp = await fetch(url, { signal: AbortSignal.timeout(60_000) });
        if (!imgResp.ok) {
          throw new Error(`Pollinations image URL ${imgResp.status}`);
        }
        return Buffer.from(await imgResp.arrayBuffer());
      }
      throw new Error(`Pollinations response had no image data: ${JSON.stringify(data).slice(0, 300)}`);
    } catch (e) {
      lastErr = e;
      if (attempt < MAX_ATTEMPTS) {
        await sleep(backoffMs(attempt));
        continue;
      }
      throw e;
    }
  }
  throw lastErr ?? new Error('Pollinations failed');
}

function sleep(ms) {
  return new Promise((r) => setTimeout(r, ms));
}

// Exponential backoff with jitter: ~3s, 6s, 12s.
function backoffMs(attempt) {
  const base = 1500 * Math.pow(2, attempt);
  const jitter = Math.floor(Math.random() * 750);
  return base + jitter;
}
