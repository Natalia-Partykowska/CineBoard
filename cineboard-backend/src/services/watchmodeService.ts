import axios from "axios";
import { env } from "../config/env";
import { NormalizedWatchProviders, NormalizedWatchProvider } from "../utils/transformers";
import { markUpstreamSuccess } from "./upstreamMonitor";
import { toUpstreamError } from "../utils/upstream";

type WatchmodeSearchResponse = {
  title_results?: Array<{ id: number }>;
};

type WatchmodeSource = {
  source_id?: number | null;
  name?: string | null;
  type?: string | null;
  logo_100px?: string | null;
  ios_url?: string | null;
  web_url?: string | null;
  display_priority?: number | null;
  region?: string | null;
};

const watchmodeClient = axios.create({
  baseURL: "https://api.watchmode.com/v1",
  timeout: 5_000,
});

export async function providers(
  tmdbId: number,
  region: string
): Promise<NormalizedWatchProviders | null> {
  try {
    const titleId = await findTitleId(tmdbId);
    if (!titleId) {
      markUpstreamSuccess("watchmode");
      return null;
    }

    const response = await watchmodeClient.get<WatchmodeSource[]>(
      `/title/${titleId}/sources/`,
      {
        params: {
          apiKey: env.watchmodeApiKey,
          regions: region,
        },
      }
    );

    markUpstreamSuccess("watchmode");
    return normalizeSources(tmdbId, region, response.data);
  } catch (error) {
    throw toUpstreamError("watchmode", error);
  }
}

async function findTitleId(tmdbId: number): Promise<number | null> {
  const response = await watchmodeClient.get<WatchmodeSearchResponse>("/search/", {
    params: {
      apiKey: env.watchmodeApiKey,
      search_field: "tmdb_movie_id",
      search_value: tmdbId,
      types: "movie",
    },
  });

  return response.data.title_results?.[0]?.id ?? null;
}

function normalizeSources(
  tmdbId: number,
  region: string,
  sources: WatchmodeSource[]
): NormalizedWatchProviders | null {
  const filtered = sources.filter((source) => {
    const sourceRegion = source.region?.toUpperCase();
    return !sourceRegion || sourceRegion === region.toUpperCase();
  });

  const flatrate = collectProviders(filtered, ["sub", "free", "tv_everywhere"]);
  const rent = collectProviders(filtered, ["rent"]);
  const buy = collectProviders(filtered, ["buy", "purchase"]);

  if (flatrate.length === 0 && rent.length === 0 && buy.length === 0) {
    return null;
  }

  return {
    region,
    link: `https://www.themoviedb.org/movie/${tmdbId}/watch?locale=${region}`,
    flatrate,
    rent,
    buy,
  };
}

function collectProviders(
  sources: WatchmodeSource[],
  kinds: string[]
): NormalizedWatchProvider[] {
  const map = new Map<number, NormalizedWatchProvider>();

  for (const source of sources) {
    const type = source.type?.toLowerCase();
    const sourceId = source.source_id ?? null;
    const name = source.name?.trim() ?? "";

    if (!type || !kinds.includes(type) || !sourceId || !name) {
      continue;
    }

    if (!map.has(sourceId)) {
      map.set(sourceId, {
        id: sourceId,
        name,
        logo_url: source.logo_100px ?? null,
        display_priority: source.display_priority ?? 0,
      });
    }
  }

  return [...map.values()].sort(
    (left, right) => left.display_priority - right.display_priority
  );
}
