#!/usr/bin/env bash
# Fast track (~30 min): load stages from a real run so the learner's team builds one story live.
# Usage: course/fast.sh start | plan [python|dotnet] | qa | retest
set -euo pipefail
source "$(dirname "$0")/lib/common.sh"
# Content lives on the course-fast branch of the template repo, which every learner can read.
REF_URL="${COURSE_FAST_URL:-https://github.com/Maitri-Services/mad-petstore-template.git}"
REF=refs/course/fast
cd "$COURSE_ROOT"

die() { echo "fast: $*" >&2; exit 1; }
preflight() {
  [ "$(git branch --show-current)" = develop ] || die "switch to develop first: git switch develop"
  [ -z "$(git status --porcelain -- . ':(exclude).beads' ':(exclude)progress')" ] || die "working tree has changes — commit or stash them first"
  git fetch -q origin develop || die "cannot reach origin — check your network/remote"
  [ "$(git rev-parse HEAD)" = "$(git rev-parse FETCH_HEAD)" ] || die "develop differs from origin/develop — pull or push first"
}
fetch_reference() { git fetch -q "$REF_URL" "+course-fast:$REF" || die "cannot fetch $REF_URL — check your network and 'gh auth status'"; }
# Copy one folder of the course-fast branch into the repo, commit and push it.
# Python content sits at the branch root; other stacks in a folder named after the stack.
stack_dir() { s=$(cat progress/stack 2>/dev/null || echo python); [ "$s" = python ] && echo "" || echo "$s/"; }
load_stage() {
  local dir; dir="$(stack_dir)$1"
  git archive "$REF" "$dir" | tar -x --strip-components="$(awk -F/ '{print NF}' <<<"$dir")"
  git add -A -- . ':(exclude).beads' ':(exclude)progress'
  git diff --cached --quiet || git commit -q -m "$2" </dev/null
  git push -q origin develop || die "push failed — fix the remote and rerun"
}
# Create the backlog items for one stage; prints "stage<TAB>id" per bead.
create_beads() {
  git show "$REF:$(stack_dir)backlog.json" | jq -c --arg s "$1" '.[] | select(.stage == $s)' | while read -r item; do
    id=$(br create "$(jq -r .title <<<"$item")" -t task -p 2 -l "$(jq -r '.labels | join(",")' <<<"$item")" \
      -d "$(jq -r .description <<<"$item")" --json </dev/null | jq -r '.id // .[0].id')
    echo "$id"
  done
}
ff_close() { br update "$1" --add-label course:fast-forwarded >/dev/null; br close "$1" -r "fast-forwarded by course/fast.sh" >/dev/null; }

fast_start() {
  mkdir -p progress
  echo fast > progress/track
  [ -s progress/fast-start ] || date +%s > progress/fast-start
  local here="$COURSE_ROOT/course/fast" settings=.claude/settings.local.json
  mkdir -p .claude
  [ -f "$settings" ] || echo '{}' > "$settings"
  jq --arg sl "bash '$here/statusline.sh'" --arg ss "bash '$here/session-start.sh'" --slurpfile tips "$here/tips.json" '
    .statusLine = {type: "command", command: $sl, refreshInterval: 1}
    | .spinnerTipsOverride = $tips[0].tips
    | .spinnerVerbs = $tips[0].verbs
    | .hooks.SessionStart = [{hooks: [{type: "command", command: $ss}]}]' "$settings" > "$settings.tmp"
  mv "$settings.tmp" "$settings"
  echo "Fast track on: status line, MAD tips and the session banner are set in $settings."
}

fast_plan() {
  local stack="${1:-python}"
  case "$stack" in python|dotnet) ;; *) die "stack must be python or dotnet" ;; esac
  [ -d .beads ] || die "run /mad-teams:agent-team-setup first (step F1)"
  [ ! -e docs/ARCHITECTURE.md ] || die "the plan is already loaded (docs/ARCHITECTURE.md exists)"
  preflight; fetch_reference
  [ "$stack" = python ] || git cat-file -e "$REF:$stack/backlog.json" 2>/dev/null \
    || die "no $stack version of the fast track yet"
  mkdir -p progress && echo "$stack" > progress/stack
  load_stage base "course: fast track — plan, overlay and app foundation from a real run"
  for id in $(create_beads plan); do ff_close "$id"; done
  story=$(create_beads team)
  qa=$(create_beads qa)
  br dep add "$qa" "$story" >/dev/null
  note "plan, overlay and foundation loaded; $story left open for the team; QA story $qa waits on it"
  emit_result S02 fast-forwarded; emit_result S04 fast-forwarded
  echo "Plan loaded. Open story for your team: $story. QA story $qa starts when it is done."
}

fast_qa() {
  qa=$(beads_json | jq -r '[.[] | select(.issue_type == "task" and .status != "closed")
    | select((.labels // []) | index("role:qa"))] | first | .id // empty')
  [ -n "$qa" ] || die "no open QA story — run course/fast.sh plan first"
  br ready --json | jq -e --arg id "$qa" 'if type == "array" then . else .issues end | any(.id == $id)' >/dev/null \
    || die "the team's story is not closed yet — QA starts after it merges"
  preflight; fetch_reference
  load_stage qa-stage "course: fast track — QA suite, plan and report from a real run"
  ff_close "$qa"
  echo "QA loaded: suite in e2e/, report in qa/test-reports/pets/index.html. QA story $qa closed."
}

fast_retest() {
  curl -sf "$COURSE_WEB_URL" >/dev/null || die "the app is not running — docker compose --profile app up -d --build"
  cd e2e
  [ -d node_modules ] || npm ci --silent
  npx playwright install chromium >/dev/null
  WEB_URL="$COURSE_WEB_URL" API_URL="$COURSE_API_URL" npx playwright test --reporter=line
}

case "${1:-}" in
  start) fast_start ;; plan) fast_plan "${2:-}" ;; qa) fast_qa ;; retest) fast_retest ;;
  *) echo "usage: course/fast.sh start | plan [python|dotnet] | qa | retest" >&2; exit 2 ;;
esac
