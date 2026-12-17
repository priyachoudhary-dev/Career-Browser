// Tiny in-memory rate limiter (fixed window, per client IP).
//
// Used on the public endpoints that call Gemini on every request
// (/api/interests, /api/narrative) so a script can't spam them and run up the
// AI bill. In-memory is enough because the backend runs as a single instance
// (one container on one EC2 box); if it ever runs as several replicas, move
// this to a shared store (e.g. Redis) or the load balancer / WAF.
//
// Behind a reverse proxy (Caddy on AWS), set TRUST_PROXY=1 so `req.ip` is the
// real client IP from X-Forwarded-For instead of the proxy's IP — otherwise
// every user would share a single bucket. See server.js.

/**
 * @param {object} opts
 * @param {number} opts.windowMs  Window length in milliseconds.
 * @param {number} opts.limit     Max requests per IP per window.
 * @param {string} [opts.name]    Label for log lines.
 */
export function rateLimit({ windowMs, limit, name = 'rate-limit' }) {
  /** @type {Map<string, { count: number, resetAt: number }>} */
  const hits = new Map();

  // Drop expired buckets once a window so the map can't grow forever.
  const sweep = setInterval(() => {
    const now = Date.now();
    for (const [key, bucket] of hits) {
      if (bucket.resetAt <= now) hits.delete(key);
    }
  }, windowMs);
  sweep.unref(); // never keep the process alive just for the sweeper

  return function rateLimitMiddleware(req, res, next) {
    const key = req.ip || req.socket?.remoteAddress || 'unknown';
    const now = Date.now();

    let bucket = hits.get(key);
    if (!bucket || bucket.resetAt <= now) {
      bucket = { count: 0, resetAt: now + windowMs };
      hits.set(key, bucket);
    }
    bucket.count += 1;

    const remaining = Math.max(0, limit - bucket.count);
    const resetSeconds = Math.ceil((bucket.resetAt - now) / 1000);
    res.set('RateLimit-Limit', String(limit));
    res.set('RateLimit-Remaining', String(remaining));
    res.set('RateLimit-Reset', String(resetSeconds));

    if (bucket.count > limit) {
      if (bucket.count === limit + 1) {
        console.warn(`[${name}] limit hit for ${key} (${limit}/${windowMs / 1000}s)`);
      }
      res.set('Retry-After', String(resetSeconds));
      return res.status(429).json({
        error: 'Too many requests. Please wait a minute and try again.',
      });
    }
    return next();
  };
}
