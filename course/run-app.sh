#!/usr/bin/env bash
# Build and start the whole app on a fresh database with a few sample pets, print its URLs.
# QA's test data is dropped. Usage: course/run-app.sh
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
cd "$COURSE_ROOT"

"$COURSE_ROOT/course/ports.sh" check >/dev/null || {
  echo "run-app: a port is busy — run course/ports.sh check" >&2; exit 1; }
docker compose --profile app down -v >/dev/null 2>&1 || true
docker compose --profile app up -d --build >/dev/null 2>&1 || {
  echo "run-app: docker compose failed — run 'docker compose --profile app up -d --build' to see why" >&2; exit 1; }

# The first build can take a few minutes; wait up to 5 for both to answer.
for _ in $(seq 1 "${RUN_APP_TRIES:-150}"); do
  if curl -fsS "$COURSE_API_URL/health" >/dev/null 2>&1 && curl -fsS "$COURSE_WEB_URL/" >/dev/null 2>&1; then
    jq -c '.[]' "$COURSE_ROOT/course/sample-pets.json" | while read -r pet; do
      curl -fsS -X POST -H 'Content-Type: application/json' -d "$pet" "$COURSE_API_URL/pet" >/dev/null 2>&1 \
        || echo "run-app: could not add sample pet $(jq -r .name <<<"$pet")" >&2
    done
    echo "App: $COURSE_WEB_URL"
    echo "API: $COURSE_API_URL"
    echo "Stop it with: docker compose --profile app down"
    exit 0
  fi
  sleep 2
done
echo "run-app: the app did not answer at $COURSE_WEB_URL — see 'docker compose --profile app logs'" >&2
exit 1
