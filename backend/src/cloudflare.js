// Cloudflare Workers AI image generation — the cheapest tier available.
//
// Model: @cf/black-forest-labs/flux-1-schnell  (FLUX.1 Schnell, 4-step rectified-flow).
// Free quota: 10,000 neurons / day on the free plan (≈ 230 images / day).
// Beyond free: ~$0.000053 per 512×512 tile + $0.00011 per step (~$0.0008 / image).
//
// Setup:
//   1. Sign up free at dash.cloudflare.com
//   2. Workers AI → Use REST API → Create API Token (with "Workers AI Read" scope)
//   3. Note your Account ID from the dashboard URL
//   4. Add to backend/.env:
//        IMAGE_PROVIDER=cloudflare
//        CLOUDFLARE_API_TOKEN=...
//        CLOUDFLARE_ACCOUNT_ID=...

const MODEL = process.env.CLOUDFLARE_IMAGE_MODEL || '@cf/black-forest-labs/flux-1-schnell';

function dimsFor(aspectRatio) {
  // FLUX schnell on CF works best at multiples of 64, capped around 1024.
  switch (aspectRatio) {
    case '3:4':  return { width: 768,  height: 1024 };
    case '4:3':  return { width: 1024, height: 768  };
    case '9:16': return { width: 576,  height: 1024 };
    case '16:9': return { width: 1024, height: 576  };
    case '21:9': return { width: 1024, height: 448  };
    default:     return { width: 1024, height: 1024 };
  }
}

function seedFor(text) {
  let h = 0;
  for (let i = 0; i < text.length; i++) h = (h * 31 + text.charCodeAt(i)) | 0;
  return Math.abs(h);
}

function creds() {
  const token = process.env.CLOUDFLARE_API_TOKEN;
  const accountId = process.env.CLOUDFLARE_ACCOUNT_ID;
  if (!token || !accountId) {
    throw new Error(
      'Cloudflare provider selected but CLOUDFLARE_API_TOKEN / CLOUDFLARE_ACCOUNT_ID ' +
      'are not set. Get them free at dash.cloudflare.com (Workers AI → REST API → Create Token).',
    );
  }
  return { token, accountId };
}

/**
 * @param {string} prompt
 * @param {object} [opts]
 * @param {string} [opts.aspectRatio]
 * @returns {Promise<Buffer>} JPEG bytes
 */
export async function generateCloudflareImage(prompt, { aspectRatio = '1:1' } = {}) {
  const { token, accountId } = creds();
  const { width, height } = dimsFor(aspectRatio);
  const url = `https://api.cloudflare.com/client/v4/accounts/${accountId}/ai/run/${MODEL}`;

  const RETRYABLE = new Set([408, 425, 429, 500, 502, 503, 504]);
  const MAX_ATTEMPTS = 3;
  let lastErr = null;

  for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
    try {
      const resp = await fetch(url, {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${token}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          prompt: prompt.slice(0, 2048), // model hard cap
          steps: 4, // schnell is designed for 4-step inference
          width,
          height,
          seed: seedFor(prompt),
        }),
        signal: AbortSignal.timeout(90_000),
      });

      if (!resp.ok) {
        const body = await resp.text().catch(() => '');
        const err = new Error(`Cloudflare ${resp.status}: ${body.slice(0, 300)}`);
        err.status = resp.status;
        if (RETRYABLE.has(resp.status) && attempt < MAX_ATTEMPTS) {
          lastErr = err;
          await sleep(1500 * attempt);
          continue;
        }
        throw err;
      }

      const data = await resp.json();
      const b64 = data?.result?.image;
      if (!b64 || typeof b64 !== 'string') {
        throw new Error(`Cloudflare returned no image. Body: ${JSON.stringify(data).slice(0, 300)}`);
      }
      const buffer = Buffer.from(b64, 'base64');
      if (buffer.length < 1024) {
        throw new Error(`Cloudflare returned suspiciously small image (${buffer.length} bytes)`);
      }
      return buffer;
    } catch (e) {
      lastErr = e;
      if (attempt < MAX_ATTEMPTS) {
        await sleep(1500 * attempt);
        continue;
      }
      throw e;
    }
  }
  throw lastErr ?? new Error('Cloudflare image generation failed');
}

function sleep(ms) {
  return new Promise((r) => setTimeout(r, ms));
}
