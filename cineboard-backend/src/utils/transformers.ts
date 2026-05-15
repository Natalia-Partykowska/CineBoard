const TMDB_POSTER_BASE = "https://image.tmdb.org/t/p/w500";
const TMDB_BACKDROP_BASE = "https://image.tmdb.org/t/p/w1280";

export type TmdbGenre = {
  id: number;
  name: string;
};

export type TmdbCastMember = {
  id: number;
  name: string;
  character?: string | null;
  profile_path?: string | null;
  order: number;
};

export type TmdbMovieSummary = {
  id: number;
  title: string;
  original_title?: string | null;
  overview?: string | null;
  poster_path?: string | null;
  backdrop_path?: string | null;
  release_date?: string | null;
  vote_average?: number | null;
  vote_count?: number | null;
  popularity?: number | null;
  genre_ids?: number[];
  original_language?: string | null;
  adult?: boolean | null;
};

export type TmdbVideo = {
  id: string;
  key: string;
  name: string;
  site: string;
  type: string;
  official?: boolean | null;
  size?: number | null;
  published_at?: string | null;
  thumbnail_url?: string | null;
};

export type TmdbMovieDetail = {
  id: number;
  imdb_id?: string | null;
  title: string;
  original_title?: string | null;
  tagline?: string | null;
  overview?: string | null;
  status?: string | null;
  release_date?: string | null;
  runtime?: number | null;
  original_language?: string | null;
  spoken_languages?: Array<{ iso_639_1?: string | null; english_name?: string | null }>;
  production_countries?: Array<{ iso_3166_1?: string | null }>;
  poster_path?: string | null;
  backdrop_path?: string | null;
  vote_average?: number | null;
  vote_count?: number | null;
  popularity?: number | null;
  budget?: number | null;
  revenue?: number | null;
  homepage?: string | null;
  adult?: boolean | null;
  genres?: TmdbGenre[];
  credits?: { cast?: TmdbCastMember[] };
};

export type TmdbPaginatedResponse<T> = {
  page: number;
  total_pages: number;
  total_results: number;
  results: T[];
  dates?: {
    minimum: string;
    maximum: string;
  };
};

export type NormalizedWatchProvider = {
  id: number;
  name: string;
  logo_url: string | null;
  display_priority: number;
};

export type NormalizedWatchProviders = {
  region: string;
  link: string | null;
  flatrate: NormalizedWatchProvider[];
  rent: NormalizedWatchProvider[];
  buy: NormalizedWatchProvider[];
};

export function toMovieSummaryDTO(movie: TmdbMovieSummary) {
  return {
    id: movie.id,
    title: movie.title,
    original_title: movie.original_title ?? null,
    overview: movie.overview ?? "",
    poster_url: buildImageURL(movie.poster_path, TMDB_POSTER_BASE),
    backdrop_url: buildImageURL(movie.backdrop_path, TMDB_BACKDROP_BASE),
    release_date: movie.release_date ?? null,
    vote_average: movie.vote_average ?? 0,
    vote_count: movie.vote_count ?? 0,
    popularity: movie.popularity ?? 0,
    genre_ids: movie.genre_ids ?? [],
    original_language: movie.original_language ?? null,
    adult: movie.adult ?? false,
  };
}

export function toMovieDetailDTO(
  movie: TmdbMovieDetail,
  videos: TmdbVideo[],
  watchProviders: NormalizedWatchProviders | null,
  castLimit: number
) {
  return {
    id: movie.id,
    imdb_id: movie.imdb_id ?? null,
    title: movie.title,
    original_title: movie.original_title ?? null,
    tagline: movie.tagline ?? null,
    overview: movie.overview ?? "",
    status: movie.status ?? null,
    release_date: movie.release_date ?? null,
    runtime_minutes: movie.runtime ?? null,
    original_language: movie.original_language ?? null,
    spoken_languages:
      movie.spoken_languages
        ?.map((language) => language.iso_639_1 || language.english_name || null)
        .filter((value): value is string => Boolean(value)) ?? [],
    production_countries:
      movie.production_countries
        ?.map((country) => country.iso_3166_1 ?? null)
        .filter((value): value is string => Boolean(value)) ?? [],
    poster_url: buildImageURL(movie.poster_path, TMDB_POSTER_BASE),
    backdrop_url: buildImageURL(movie.backdrop_path, TMDB_BACKDROP_BASE),
    vote_average: movie.vote_average ?? 0,
    vote_count: movie.vote_count ?? 0,
    popularity: movie.popularity ?? 0,
    budget: movie.budget ?? null,
    revenue: movie.revenue ?? null,
    homepage: normalizeOptionalString(movie.homepage),
    adult: movie.adult ?? false,
    genres: (movie.genres ?? []).map((genre) => ({
      id: genre.id,
      name: genre.name,
    })),
    cast: (movie.credits?.cast ?? [])
      .sort((left, right) => left.order - right.order)
      .slice(0, castLimit)
      .map((castMember) => ({
        id: castMember.id,
        name: castMember.name,
        character: castMember.character ?? "",
        profile_url: buildImageURL(castMember.profile_path, "https://image.tmdb.org/t/p/w185"),
        order: castMember.order,
      })),
    videos: videos.map((video) => ({
      id: video.id,
      key: video.key,
      name: video.name,
      site: video.site,
      type: video.type,
      official: video.official ?? false,
      size: video.size ?? null,
      published_at: video.published_at ?? null,
      thumbnail_url: video.key
        ? `https://i.ytimg.com/vi/${video.key}/hqdefault.jpg`
        : null,
    })),
    watch_providers: watchProviders
      ? {
          region: watchProviders.region,
          link: watchProviders.link,
          flatrate: watchProviders.flatrate,
          rent: watchProviders.rent,
          buy: watchProviders.buy,
        }
      : null,
  };
}

export function toPaginatedResponseDTO<T>(
  response: TmdbPaginatedResponse<TmdbMovieSummary>,
  mapItem: (movie: TmdbMovieSummary) => T
) {
  return {
    page: response.page,
    total_pages: response.total_results === 0 ? 0 : response.total_pages,
    total_results: response.total_results,
    ...(response.dates ? { dates: response.dates } : {}),
    results: response.results.map(mapItem),
  };
}

function buildImageURL(path: string | null | undefined, base: string): string | null {
  if (!path) {
    return null;
  }

  return `${base}${path}`;
}

function normalizeOptionalString(value: string | null | undefined): string | null {
  if (!value) {
    return null;
  }

  const trimmed = value.trim();
  return trimmed.length > 0 ? trimmed : null;
}
