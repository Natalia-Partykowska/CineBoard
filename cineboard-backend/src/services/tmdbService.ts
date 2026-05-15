import axios from "axios";
import { env } from "../config/env";
import { TmdbMovieDetail, TmdbMovieSummary, TmdbPaginatedResponse } from "../utils/transformers";
import { markUpstreamSuccess } from "./upstreamMonitor";
import { toUpstreamError } from "../utils/upstream";

type TmdbGenresResponse = {
  genres: Array<{ id: number; name: string }>;
};

const tmdbClient = axios.create({
  baseURL: "https://api.themoviedb.org/3",
  timeout: 5_000,
});

function baseParams(language: string) {
  return {
    api_key: env.tmdbApiKey,
    language,
  };
}

async function get<T>(path: string, params: Record<string, unknown>): Promise<T> {
  try {
    const response = await tmdbClient.get<T>(path, { params });
    markUpstreamSuccess("tmdb");
    return response.data;
  } catch (error) {
    throw toUpstreamError("tmdb", error);
  }
}

export async function trending(
  window: "day" | "week",
  page: number,
  language: string
): Promise<TmdbPaginatedResponse<TmdbMovieSummary>> {
  return get(`/trending/movie/${window}`, {
    ...baseParams(language),
    page,
  });
}

export async function popular(
  page: number,
  region: string,
  language: string
): Promise<TmdbPaginatedResponse<TmdbMovieSummary>> {
  return get("/movie/popular", {
    ...baseParams(language),
    page,
    region,
  });
}

export async function upcoming(
  page: number,
  region: string,
  language: string
): Promise<TmdbPaginatedResponse<TmdbMovieSummary>> {
  return get("/movie/upcoming", {
    ...baseParams(language),
    page,
    region,
  });
}

export async function topRated(
  page: number,
  region: string,
  language: string
): Promise<TmdbPaginatedResponse<TmdbMovieSummary>> {
  return get("/movie/top_rated", {
    ...baseParams(language),
    page,
    region,
  });
}

export async function search(
  query: string,
  page: number,
  language: string,
  includeAdult: boolean,
  year?: number
): Promise<TmdbPaginatedResponse<TmdbMovieSummary>> {
  return get("/search/movie", {
    ...baseParams(language),
    query,
    page,
    include_adult: includeAdult,
    ...(year ? { year } : {}),
  });
}

export async function movieDetail(
  id: number,
  language: string
): Promise<TmdbMovieDetail> {
  return get(`/movie/${id}`, {
    ...baseParams(language),
    append_to_response: "credits",
  });
}

export async function genres(language: string): Promise<TmdbGenresResponse> {
  return get("/genre/movie/list", {
    ...baseParams(language),
  });
}

export async function discover(
  genreId: number,
  sortBy: string,
  page: number,
  language: string,
  region: string,
  minVoteCount: number
): Promise<TmdbPaginatedResponse<TmdbMovieSummary>> {
  return get("/discover/movie", {
    ...baseParams(language),
    with_genres: genreId,
    sort_by: sortBy,
    page,
    region,
    "vote_count.gte": minVoteCount,
  });
}

export async function videos(
  id: number,
  language: string
): Promise<{ results: Array<Record<string, unknown>> }> {
  return get(`/movie/${id}/videos`, {
    ...baseParams(language),
  });
}
