import type { NextFunction, Request, Response } from "express";
import { HttpError } from "../errors/HttpError";

const REQUESTS_PER_MINUTE = 60;
const WINDOW_MS = 60_000;

type RateLimitEntry = {
  count: number;
  resetAt: number;
};

const buckets = new Map<string, RateLimitEntry>();

function getClientKey(req: Request): string {
  const forwardedFor = req.header("x-forwarded-for");

  if (forwardedFor) {
    return forwardedFor.split(",")[0].trim();
  }

  return req.ip || "unknown";
}

export function rateLimit(
  req: Request,
  res: Response,
  next: NextFunction
): void {
  const now = Date.now();
  const clientKey = getClientKey(req);
  const existing = buckets.get(clientKey);

  if (!existing || existing.resetAt <= now) {
    buckets.set(clientKey, {
      count: 1,
      resetAt: now + WINDOW_MS,
    });
    res.setHeader("X-RateLimit-Remaining", String(REQUESTS_PER_MINUTE - 1));
    next();
    return;
  }

  if (existing.count >= REQUESTS_PER_MINUTE) {
    res.setHeader("X-RateLimit-Remaining", "0");
    next(
      new HttpError(429, "RATE_LIMITED", "Rate limit exceeded.", {
        limit: REQUESTS_PER_MINUTE,
        window_ms: WINDOW_MS,
      })
    );
    return;
  }

  existing.count += 1;
  res.setHeader(
    "X-RateLimit-Remaining",
    String(REQUESTS_PER_MINUTE - existing.count)
  );
  next();
}
