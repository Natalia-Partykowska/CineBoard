export class UpstreamServiceError extends Error {
  readonly upstream: "tmdb" | "youtube" | "watchmode";
  readonly status?: number;
  readonly isTimeout: boolean;

  constructor(
    upstream: "tmdb" | "youtube" | "watchmode",
    message: string,
    options?: {
      status?: number;
      isTimeout?: boolean;
    }
  ) {
    super(message);
    this.name = "UpstreamServiceError";
    this.upstream = upstream;
    this.status = options?.status;
    this.isTimeout = options?.isTimeout ?? false;
  }
}
