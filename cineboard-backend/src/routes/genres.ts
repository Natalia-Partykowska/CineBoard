import { Router } from "express";
import { HttpError } from "../errors/HttpError";
import { UpstreamServiceError } from "../errors/UpstreamServiceError";
import { cacheMiddleware } from "../middleware/cache";
import * as tmdbService from "../services/tmdbService";
import { asyncHandler } from "../utils/asyncHandler";
import {
  assertPageInRange,
  parseGenreId,
  parseGenreSort,
  parseLanguage,
  parseMinVoteCount,
  parsePage,
  parseRegion,
} from "../utils/request";
import { toMovieSummaryDTO, toPaginatedResponseDTO } from "../utils/transformers";

export const genresRouter = Router();

genresRouter.get(
  "/",
  cacheMiddleware(86400),
  asyncHandler(async (req, res) => {
    const language = parseLanguage(req);
    const response = await tmdbService.genres(language);

    res.status(200).json({
      genres: response.genres.map((genre) => ({
        id: genre.id,
        name: genre.name,
      })),
    });
  })
);

genresRouter.get(
  "/:id/movies",
  cacheMiddleware(1800),
  asyncHandler(async (req, res) => {
    const genreId = parseGenreId(req);
    const page = parsePage(req);
    const sortBy = parseGenreSort(req);
    const language = parseLanguage(req);
    const region = parseRegion(req);
    const minVoteCount = parseMinVoteCount(req);

    const genreList = await tmdbService.genres(language);
    const knownGenre = genreList.genres.some((genre) => genre.id === genreId);
    if (!knownGenre) {
      throw new HttpError(404, "GENRE_NOT_FOUND", "Genre not found.", {
        genre_id: genreId,
      });
    }

    const response = await tmdbService.discover(
      genreId,
      sortBy,
      page,
      language,
      region,
      minVoteCount
    );

    assertPageInRange(page, response.total_pages);
    res.status(200).json(toPaginatedResponseDTO(response, toMovieSummaryDTO));
  })
);

export function mapGenreRouteError(error: unknown): never {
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
