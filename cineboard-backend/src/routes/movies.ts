import { Router } from "express";
import { HttpError } from "../errors/HttpError";
import { UpstreamServiceError } from "../errors/UpstreamServiceError";
import { cacheMiddleware } from "../middleware/cache";
import * as tmdbService from "../services/tmdbService";
import * as watchmodeService from "../services/watchmodeService";
import * as youtubeService from "../services/youtubeService";
import { asyncHandler } from "../utils/asyncHandler";
import {
  parseDetailOptions,
  parseIncludeAdult,
  parseLanguage,
  parseMovieId,
  parseOptionalYear,
  parsePage,
  parseRegion,
  parseSearchQuery,
  parseTimeWindow,
  assertPageInRange,
} from "../utils/request";
import {
  toMovieDetailDTO,
  toMovieSummaryDTO,
  toPaginatedResponseDTO,
} from "../utils/transformers";

export const moviesRouter = Router();

moviesRouter.get(
  "/trending",
  cacheMiddleware(600),
  asyncHandler(async (req, res) => {
    const page = parsePage(req);
    const timeWindow = parseTimeWindow(req);
    const language = parseLanguage(req);

    const response = await tmdbService.trending(timeWindow, page, language);
    assertPageInRange(page, response.total_pages);
    res.status(200).json(toPaginatedResponseDTO(response, toMovieSummaryDTO));
  })
);

moviesRouter.get(
  "/popular",
  cacheMiddleware(1800),
  asyncHandler(async (req, res) => {
    const page = parsePage(req);
    const region = parseRegion(req);
    const language = parseLanguage(req);

    const response = await tmdbService.popular(page, region, language);
    assertPageInRange(page, response.total_pages);
    res.status(200).json(toPaginatedResponseDTO(response, toMovieSummaryDTO));
  })
);

moviesRouter.get(
  "/upcoming",
  cacheMiddleware(3600),
  asyncHandler(async (req, res) => {
    const page = parsePage(req);
    const region = parseRegion(req);
    const language = parseLanguage(req);

    const response = await tmdbService.upcoming(page, region, language);
    assertPageInRange(page, response.total_pages);
    res.status(200).json(toPaginatedResponseDTO(response, toMovieSummaryDTO));
  })
);

moviesRouter.get(
  "/top-rated",
  cacheMiddleware(21600),
  asyncHandler(async (req, res) => {
    const page = parsePage(req);
    const region = parseRegion(req);
    const language = parseLanguage(req);

    const response = await tmdbService.topRated(page, region, language);
    assertPageInRange(page, response.total_pages);
    res.status(200).json(toPaginatedResponseDTO(response, toMovieSummaryDTO));
  })
);

moviesRouter.get(
  "/search",
  cacheMiddleware(300),
  asyncHandler(async (req, res) => {
    const query = parseSearchQuery(req);
    const page = parsePage(req);
    const language = parseLanguage(req);
    const includeAdult = parseIncludeAdult(req);
    const year = parseOptionalYear(req);

    const response = await tmdbService.search(
      query,
      page,
      language,
      includeAdult,
      year
    );
    assertPageInRange(page, response.total_pages);
    res.status(200).json(toPaginatedResponseDTO(response, toMovieSummaryDTO));
  })
);

moviesRouter.get(
  "/:id",
  cacheMiddleware(1800),
  asyncHandler(async (req, res) => {
    const movieId = parseMovieId(req);
    const options = parseDetailOptions(req);
    try {
      const detailPromise = tmdbService.movieDetail(movieId, options.language);
      const watchProvidersPromise = watchmodeService
        .providers(movieId, options.region)
        .catch((error: unknown) => {
          if (error instanceof UpstreamServiceError) {
            return null;
          }
          throw error;
        });

      const [detail, watchProviders] = await Promise.all([
        detailPromise,
        watchProvidersPromise,
      ]);

      const videos = await youtubeService
        .videos(
          {
            title: detail.title,
            originalTitle: detail.original_title,
            releaseDate: detail.release_date,
          },
          options.language,
          options.videosOnlyOfficial
        )
        .catch((error: unknown) => {
          if (error instanceof UpstreamServiceError) {
            return [];
          }
          throw error;
        });

      res.status(200).json(
        toMovieDetailDTO(detail, videos, watchProviders, options.castLimit)
      );
    } catch (error) {
      if (
        error instanceof UpstreamServiceError &&
        error.upstream === "tmdb" &&
        error.status === 404
      ) {
        throw new HttpError(404, "MOVIE_NOT_FOUND", "Movie not found.", {
          movie_id: movieId,
        });
      }

      throw error;
    }
  })
);

export function mapMovieRouteError(error: unknown): never {
  if (error instanceof UpstreamServiceError) {
    if (error.isTimeout) {
      throw new HttpError(
        504,
        "UPSTREAM_TIMEOUT",
        "An upstream service timed out."
      );
    }

    throw new HttpError(502, "UPSTREAM_ERROR", "An upstream service failed.");
  }

  throw error;
}
