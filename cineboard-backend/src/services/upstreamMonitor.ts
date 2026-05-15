type UpstreamStatus = "unknown" | "ok" | "degraded";
type UpstreamName = "tmdb" | "youtube" | "watchmode";

const upstreamStatus: Record<UpstreamName, UpstreamStatus> = {
  tmdb: "unknown",
  youtube: "unknown",
  watchmode: "unknown",
};

export function markUpstreamSuccess(upstream: UpstreamName): void {
  upstreamStatus[upstream] = "ok";
}

export function markUpstreamFailure(upstream: UpstreamName): void {
  upstreamStatus[upstream] = "degraded";
}

export function getUpstreamStatuses(): Record<UpstreamName, UpstreamStatus> {
  return { ...upstreamStatus };
}
