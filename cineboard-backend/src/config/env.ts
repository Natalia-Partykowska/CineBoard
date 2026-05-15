import dotenv from "dotenv";

dotenv.config();

const REQUIRED_ENV_VARS = [
  "TMDB_API_KEY",
  "YOUTUBE_API_KEY",
  "WATCHMODE_API_KEY",
] as const;

type RequiredEnvVar = (typeof REQUIRED_ENV_VARS)[number];

function getMissingEnvVars(): RequiredEnvVar[] {
  return REQUIRED_ENV_VARS.filter((key) => {
    const value = process.env[key];
    return typeof value !== "string" || value.trim().length === 0;
  });
}

export function validateEnv(): void {
  const missing = getMissingEnvVars();

  if (missing.length === 0) {
    return;
  }

  console.error(
    `Missing required environment variables: ${missing.join(", ")}. ` +
      "Copy .env.example to .env and fill in the API keys."
  );
  process.exit(1);
}

export const env = {
  port: Number.parseInt(process.env.PORT ?? "3000", 10),
  tmdbApiKey: process.env.TMDB_API_KEY ?? "",
  youtubeApiKey: process.env.YOUTUBE_API_KEY ?? "",
  watchmodeApiKey: process.env.WATCHMODE_API_KEY ?? "",
};
