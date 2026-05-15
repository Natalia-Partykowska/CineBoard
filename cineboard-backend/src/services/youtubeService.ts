import axios from "axios";
import { env } from "../config/env";
import { TmdbVideo } from "../utils/transformers";
import { markUpstreamSuccess } from "./upstreamMonitor";
import { toUpstreamError } from "../utils/upstream";

type YouTubeSearchItem = {
  id?: {
    videoId?: string;
  };
  snippet?: {
    title?: string;
    publishedAt?: string;
    thumbnails?: {
      high?: { url?: string };
      medium?: { url?: string };
      default?: { url?: string };
    };
  };
};

type YouTubeSearchResponse = {
  items?: YouTubeSearchItem[];
};

export type MovieVideoQuery = {
  title: string;
  originalTitle?: string | null;
  releaseDate?: string | null;
};

const youtubeClient = axios.create({
  baseURL: "https://www.googleapis.com/youtube/v3",
  timeout: 5_000,
});

export async function videos(
  movie: MovieVideoQuery,
  language: string,
  videosOnlyOfficial: boolean
): Promise<TmdbVideo[]> {
  try {
    const queries = buildQueries(movie);
    const relevanceLanguage = toYouTubeLanguage(language);
    const responses = await Promise.all(
      queries.map((query) =>
        youtubeClient.get<YouTubeSearchResponse>("/search", {
          params: {
            key: env.youtubeApiKey,
            part: "snippet",
            type: "video",
            videoEmbeddable: "true",
            maxResults: 10,
            q: query,
            relevanceLanguage,
          },
        })
      )
    );

    const results = dedupeVideos(
      responses.flatMap((response) =>
        (response.data.items ?? []).map((item) => toVideoDTO(item, movie))
      )
    )
      .filter((video): video is TmdbVideo => video !== null)
      .filter((video) => (videosOnlyOfficial ? video.official : true))
      .sort(compareVideos);

    markUpstreamSuccess("youtube");
    return results;
  } catch (error) {
    throw toUpstreamError("youtube", error);
  }
}

function buildQueries(movie: MovieVideoQuery): string[] {
  const year = movie.releaseDate ? movie.releaseDate.slice(0, 4) : "";
  const candidates = [
    `${movie.originalTitle ?? movie.title} official trailer ${year}`.trim(),
    `${movie.title} official trailer ${year}`.trim(),
    `${movie.originalTitle ?? movie.title} trailer ${year}`.trim(),
  ];

  return [...new Set(candidates.filter((value) => value.length > 0))];
}

function toYouTubeLanguage(language: string): string {
  const [baseLanguage] = language.split("-");
  return baseLanguage || "en";
}

function toVideoDTO(
  item: YouTubeSearchItem,
  movie: MovieVideoQuery
): TmdbVideo | null {
  const videoId = item.id?.videoId;
  const title = item.snippet?.title?.trim();

  if (!videoId || !title) {
    return null;
  }

  return {
    id: videoId,
    key: videoId,
    name: title,
    site: "YouTube",
    type: inferVideoType(title),
    official: inferOfficial(title, movie),
    size: null,
    published_at: item.snippet?.publishedAt ?? null,
    thumbnail_url:
      item.snippet?.thumbnails?.high?.url ??
      item.snippet?.thumbnails?.medium?.url ??
      item.snippet?.thumbnails?.default?.url ??
      null,
  };
}

function inferVideoType(title: string): string {
  const normalized = title.toLowerCase();

  if (normalized.includes("trailer")) {
    return "Trailer";
  }

  if (normalized.includes("teaser")) {
    return "Teaser";
  }

  if (normalized.includes("clip")) {
    return "Clip";
  }

  if (normalized.includes("featurette")) {
    return "Featurette";
  }

  if (normalized.includes("behind")) {
    return "Behind the Scenes";
  }

  return "Trailer";
}

function inferOfficial(title: string, movie: MovieVideoQuery): boolean {
  const normalized = title.toLowerCase();
  const originalTitle = (movie.originalTitle ?? movie.title).toLowerCase();

  return (
    normalized.includes("official") &&
    normalized.includes("trailer") &&
    !normalized.includes("fan") &&
    !normalized.includes("concept") &&
    !normalized.includes("reaction") &&
    !normalized.includes("review") &&
    normalized.includes(originalTitle.split(":")[0].trim())
  );
}

function dedupeVideos(videos: Array<TmdbVideo | null>): Array<TmdbVideo | null> {
  const map = new Map<string, TmdbVideo>();

  for (const video of videos) {
    if (!video) {
      continue;
    }

    if (!map.has(video.key)) {
      map.set(video.key, video);
    }
  }

  return [...map.values()];
}

function compareVideos(left: TmdbVideo, right: TmdbVideo): number {
  const leftScore = scoreVideo(left);
  const rightScore = scoreVideo(right);

  if (leftScore !== rightScore) {
    return rightScore - leftScore;
  }

  const leftTimestamp = Date.parse(left.published_at ?? "");
  const rightTimestamp = Date.parse(right.published_at ?? "");

  return (Number.isNaN(leftTimestamp) ? 0 : leftTimestamp) -
    (Number.isNaN(rightTimestamp) ? 0 : rightTimestamp);
}

function scoreVideo(video: TmdbVideo): number {
  const normalized = video.name.toLowerCase();
  let score = 0;

  if (video.type === "Trailer") {
    score += 100;
  } else if (video.type === "Teaser") {
    score += 60;
  } else if (video.type === "Clip") {
    score += 20;
  }

  if (video.official) {
    score += 80;
  }

  if (normalized.includes("official trailer")) {
    score += 60;
  }

  if (normalized.includes("trailer #1")) {
    score += 20;
  }

  if (normalized.includes("teaser")) {
    score -= 10;
  }

  if (normalized.includes("clip")) {
    score -= 20;
  }

  if (normalized.includes("featurette")) {
    score -= 30;
  }

  if (normalized.includes("behind")) {
    score -= 40;
  }

  if (normalized.includes("reaction")) {
    score -= 80;
  }

  if (normalized.includes("review")) {
    score -= 80;
  }

  if (normalized.includes("fan-made") || normalized.includes("fan made")) {
    score -= 120;
  }

  if (normalized.includes("concept")) {
    score -= 120;
  }

  if (normalized.includes("napisy")) {
    score -= 15;
  }

  if (normalized.includes("pl")) {
    score -= 5;
  }

  if (normalized.includes("[hd]")) {
    score += 5;
  }

  return score;
}
