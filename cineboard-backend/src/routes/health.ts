import { Router } from "express";
import { cacheMiddleware, getCacheStats } from "../middleware/cache";
import { getUpstreamStatuses } from "../services/upstreamMonitor";

export const healthRouter = Router();

healthRouter.get("/health", cacheMiddleware(0), (_req, res) => {
  const upstreams = getUpstreamStatuses();
  const degraded = Object.values(upstreams).includes("degraded");

  res.status(200).json({
    status: degraded ? "degraded" : "ok",
    version: "1.0.0",
    uptime_seconds: process.uptime(),
    upstreams,
    cache: getCacheStats(),
  });
});
