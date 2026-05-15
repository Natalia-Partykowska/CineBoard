#!/usr/bin/env bash
set -euo pipefail

BASE_URL="${BASE_URL:-http://127.0.0.1:3000/api/v1}"

curl --fail --silent --show-error "${BASE_URL}/health" >/dev/null
curl --fail --silent --show-error "${BASE_URL}/movies/trending?time_window=week&page=1" >/dev/null
curl --fail --silent --show-error "${BASE_URL}/movies/popular?page=1" >/dev/null
curl --fail --silent --show-error "${BASE_URL}/movies/upcoming?page=1" >/dev/null
curl --fail --silent --show-error "${BASE_URL}/movies/top-rated?page=1" >/dev/null
curl --fail --silent --show-error "${BASE_URL}/movies/search?query=inception&page=1" >/dev/null
curl --fail --silent --show-error "${BASE_URL}/movies/27205" >/dev/null
curl --fail --silent --show-error "${BASE_URL}/genres" >/dev/null
curl --fail --silent --show-error "${BASE_URL}/genres/28/movies?page=1" >/dev/null

status_code="$(
  curl --silent --show-error --output /tmp/cineboard-smoke-404.json \
    --write-out "%{http_code}" \
    "${BASE_URL}/movies/999999999"
)"

if [[ "${status_code}" != "404" ]]; then
  echo "Expected /movies/999999999 to return 404, got ${status_code}" >&2
  exit 1
fi

echo "Smoke checks passed."
