import axios from "axios";
import { UpstreamServiceError } from "../errors/UpstreamServiceError";
import { markUpstreamFailure } from "../services/upstreamMonitor";

export function toUpstreamError(
  upstream: "tmdb" | "youtube" | "watchmode",
  error: unknown
): UpstreamServiceError {
  markUpstreamFailure(upstream);

  if (axios.isAxiosError(error)) {
    const status = error.response?.status;
    const code = typeof error.code === "string" ? error.code : "";
    const isTimeout = code === "ECONNABORTED";
    const message =
      error.response?.statusText || error.message || "Upstream request failed.";

    return new UpstreamServiceError(upstream, message, { status, isTimeout });
  }

  return new UpstreamServiceError(upstream, "Upstream request failed.");
}
