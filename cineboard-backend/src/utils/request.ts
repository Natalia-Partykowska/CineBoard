import type { Request } from "express";
import { HttpError } from "../errors/HttpError";

export type DetailQueryOptions = {
  language: string;
  region: string;
  videosOnlyOfficial: boolean;
  castLimit: number;
};

export function parsePage(req: Request): number {
  return parseIntegerQuery(req, "page", 1, 1, 1000);
}

export function parseLanguage(req: Request): string {
  const queryLanguage = getOptionalString(req.query.language);
  if (queryLanguage) {
    return queryLanguage;
  }

  const headerLanguage = req.header("Accept-Language")?.split(",")[0]?.trim();
  return headerLanguage || "pl-PL";
}

export function parseRegion(req: Request): string {
  const region = getOptionalString(req.query.region)?.toUpperCase() ?? "PL";

  if (!/^[A-Z]{2}$/.test(region)) {
    throw new HttpError(400, "VALIDATION_ERROR", "Invalid region parameter.", {
      region,
    });
  }

  return region;
}

export function parseTimeWindow(req: Request): "day" | "week" {
  const value = getOptionalString(req.query.time_window) ?? "week";

  if (value !== "day" && value !== "week") {
    throw new HttpError(
      400,
      "VALIDATION_ERROR",
      "time_window must be 'day' or 'week'.",
      { time_window: value }
    );
  }

  return value;
}

export function parseSearchQuery(req: Request): string {
  const query = getOptionalString(req.query.query);

  if (!query) {
    throw new HttpError(
      400,
      "MISSING_QUERY",
      "Missing required query parameter: query."
    );
  }

  if (query.length < 1 || query.length > 200) {
    throw new HttpError(400, "VALIDATION_ERROR", "Invalid query length.", {
      min_length: 1,
      max_length: 200,
    });
  }

  return query;
}

export function parseIncludeAdult(req: Request): boolean {
  return parseBooleanQuery(req, "include_adult", false);
}

export function parseOptionalYear(req: Request): number | undefined {
  const year = getOptionalString(req.query.year);
  if (!year) {
    return undefined;
  }

  const parsed = Number.parseInt(year, 10);
  if (!Number.isInteger(parsed) || parsed < 1874 || parsed > 3000) {
    throw new HttpError(400, "VALIDATION_ERROR", "Invalid year parameter.", {
      year,
    });
  }

  return parsed;
}

export function parseGenreSort(
  req: Request
):
  | "popularity.desc"
  | "vote_average.desc"
  | "release_date.desc"
  | "primary_release_date.desc" {
  const value = getOptionalString(req.query.sort_by) ?? "popularity.desc";
  const allowed = new Set([
    "popularity.desc",
    "vote_average.desc",
    "release_date.desc",
    "primary_release_date.desc",
  ]);

  if (!allowed.has(value)) {
    throw new HttpError(400, "VALIDATION_ERROR", "Invalid sort_by parameter.", {
      sort_by: value,
    });
  }

  return value as
    | "popularity.desc"
    | "vote_average.desc"
    | "release_date.desc"
    | "primary_release_date.desc";
}

export function parseMinVoteCount(req: Request): number {
  return parseIntegerQuery(req, "min_vote_count", 100, 0, 1_000_000);
}

export function parseMovieId(req: Request): number {
  return parsePathInteger(req.params.id, "movie_id");
}

export function parseGenreId(req: Request): number {
  return parsePathInteger(req.params.id, "genre_id");
}

export function parseDetailOptions(req: Request): DetailQueryOptions {
  return {
    language: parseLanguage(req),
    region: parseRegion(req),
    videosOnlyOfficial: parseBooleanQuery(req, "videos_only_official", true),
    castLimit: parseIntegerQuery(req, "cast_limit", 12, 1, 50),
  };
}

export function assertPageInRange(page: number, totalPages: number): void {
  if (totalPages === 0) {
    if (page > 1) {
      throw new HttpError(
        422,
        "PAGE_OUT_OF_RANGE",
        "Requested page is outside available page range.",
        { page, total_pages: totalPages }
      );
    }
    return;
  }

  if (page < 1 || page > totalPages) {
    throw new HttpError(
      422,
      "PAGE_OUT_OF_RANGE",
      "Requested page is outside available page range.",
      { page, total_pages: totalPages }
    );
  }
}

function parseBooleanQuery(
  req: Request,
  key: string,
  fallback: boolean
): boolean {
  const rawValue = getOptionalString(req.query[key]);
  if (rawValue === undefined) {
    return fallback;
  }

  if (rawValue === "true") {
    return true;
  }

  if (rawValue === "false") {
    return false;
  }

  throw new HttpError(400, "VALIDATION_ERROR", `Invalid ${key} parameter.`, {
    [key]: rawValue,
  });
}

function parseIntegerQuery(
  req: Request,
  key: string,
  fallback: number,
  min: number,
  max: number
): number {
  const rawValue = getOptionalString(req.query[key]);
  if (rawValue === undefined) {
    return fallback;
  }

  const parsed = Number.parseInt(rawValue, 10);
  if (!Number.isInteger(parsed) || parsed < min || parsed > max) {
    throw new HttpError(400, "VALIDATION_ERROR", `Invalid ${key} parameter.`, {
      [key]: rawValue,
      min,
      max,
    });
  }

  return parsed;
}

function parsePathInteger(value: string | undefined, key: string): number {
  const parsed = Number.parseInt(value ?? "", 10);
  if (!Number.isInteger(parsed) || parsed <= 0) {
    throw new HttpError(400, "VALIDATION_ERROR", `Invalid ${key} parameter.`, {
      [key]: value,
    });
  }

  return parsed;
}

function getOptionalString(value: unknown): string | undefined {
  if (typeof value !== "string") {
    return undefined;
  }

  const normalized = value.trim();
  return normalized.length > 0 ? normalized : undefined;
}
