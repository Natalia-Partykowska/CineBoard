import type { NextFunction, Request, Response } from "express";
import { HttpError } from "../errors/HttpError";

export function notFoundHandler(
  req: Request,
  _res: Response,
  next: NextFunction
): void {
  next(
    new HttpError(404, "NOT_FOUND", "The requested resource was not found.", {
      path: req.originalUrl,
    })
  );
}

export function errorHandler(
  error: unknown,
  req: Request,
  res: Response,
  _next: NextFunction
): void {
  res.setHeader("X-Cache", "MISS");
  res.setHeader("Cache-Control", "no-store");

  if (error instanceof HttpError) {
    res.status(error.status).json({
      error: {
        code: error.code,
        message: error.message,
        status: error.status,
        request_id: req.requestId,
        details: error.details ?? {},
      },
    });
    return;
  }

  console.error(`[${req.requestId}] Unhandled error`, error);
  res.status(500).json({
    error: {
      code: "INTERNAL_ERROR",
      message: "An unexpected error occurred.",
      status: 500,
      request_id: req.requestId,
      details: {},
    },
  });
}
