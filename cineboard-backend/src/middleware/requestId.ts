import { randomUUID } from "node:crypto";
import type { NextFunction, Request, Response } from "express";

export function requestId(
  req: Request,
  res: Response,
  next: NextFunction
): void {
  const incomingId = req.header("X-Request-ID");
  const requestId = incomingId && incomingId.trim().length > 0
    ? incomingId
    : randomUUID();

  req.requestId = requestId;
  res.setHeader("X-Request-ID", requestId);
  next();
}
