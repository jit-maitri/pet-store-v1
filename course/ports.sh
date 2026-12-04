#!/usr/bin/env bash
# Check the app's local ports; if one is busy, write free ones to .env. Usage: course/ports.sh check|use-free
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
cd "$COURSE_ROOT"
NAMES=(web api db); VARS=(WEB_PORT API_PORT DB_PORT); PORTS=("$WEB_PORT" "$API_PORT" "$DB_PORT")

# Node is a course prerequisite and binds the same way on macOS, Linux and WSL.
can_bind() { node -e 'require("net").createServer().once("error",()=>process.exit(1)).listen({port:+process.argv[1],host:"0.0.0.0"},function(){this.close(()=>process.exit(0))})' "$1"; }
# Containers of this repo's own compose project don't count as a clash.
ours() { [ -n "$(docker ps -q --filter "publish=$1" --filter "label=com.docker.compose.project.working_dir=$COURSE_ROOT" 2>/dev/null)" ]; }
owner() { docker ps --filter "publish=$1" --format '{{.Names}}' 2>/dev/null | head -1; }
busy() { ! ours "$1" && { ! can_bind "$1" || [ -n "$(owner "$1")" ]; }; }

check() {
  local i p o bad=0
  for i in 0 1 2; do
    p=${PORTS[$i]}
    if busy "$p"; then
      bad=1; o=$(owner "$p")
      echo "✗ ${NAMES[$i]} port $p is in use${o:+ by container $o}"
    else echo "✓ ${NAMES[$i]} port $p is free"; fi
  done
  return $bad
}

use_free() {
  local i p
  touch .env
  for i in 0 1 2; do
    p=${PORTS[$i]}
    busy "$p" || continue
    while busy "$p"; do p=$((p + 100)); done
    grep -v "^${VARS[$i]}=" .env > .env.tmp || true; echo "${VARS[$i]}=$p" >> .env.tmp; mv .env.tmp .env
    echo "${NAMES[$i]}: port $p"
  done
  echo "Saved in .env; docker compose and the course read it."
}

case "${1:-}" in
  check) check ;; use-free) use_free ;;
  *) echo "usage: course/ports.sh check|use-free" >&2; exit 2 ;;
esac
