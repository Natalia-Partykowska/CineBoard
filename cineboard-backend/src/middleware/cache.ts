import NodeCache from "node-cache";
import type { NextFunction, Request, Response } from "express";

type CacheEntry = {
  status: number;
  body: unknown;
};

const responseCache = new NodeCache({
  useClones: false,
  stdTTL: 0,
  checkperiod: 120,
});

let cacheHits = 0;
let cacheMisses = 0;

export function cacheMiddleware(ttlSeconds: number) {
  return (req: Request, res: Response, next: NextFunction): void => {
    if (ttlSeconds <= 0) {
      res.setHeader("X-Cache", "MISS");
      res.setHeader("Cache-Control", "no-store");
      next();
      return;
    }

    const cacheKey = req.originalUrl;
    const cached = responseCache.get<CacheEntry>(cacheKey);

    if (cached) {
      cacheHits += 1;
      res.setHeader("X-Cache", "HIT");
      res.setHeader("Cache-Control", `public, max-age=${ttlSeconds}`);
      res.status(cached.status).json(cached.body);
      return;
    }

    cacheMisses += 1;
    res.setHeader("X-Cache", "MISS");
    res.setHeader("Cache-Control", `public, max-age=${ttlSeconds}`);

    const originalJson = res.json.bind(res);
    res.json = ((body: unknown) => {
      if (res.statusCode >= 200 && res.statusCode < 300) {
        responseCache.set(
          cacheKey,
          {
            status: res.statusCode,
            body,
          },
          ttlSeconds
        );
      }

      return originalJson(body);
    }) as typeof res.json;

    next();
  };
}

export function getCacheStats() {
  const requests = cacheHits + cacheMisses;
  const hitRatio = requests === 0 ? 0 : cacheHits / requests;
  const bytes = responseCache
    .keys()
    .reduce((sum, key) => {
      const entry = responseCache.get<CacheEntry>(key);
      if (!entry) {
        return sum;
      }

      return sum + Buffer.byteLength(JSON.stringify(entry.body), "utf8");
    }, 0);

  return {
    hit_ratio: Number(hitRatio.toFixed(2)),
    size_mb: Number((bytes / (1024 * 1024)).toFixed(3)),
  };
}
