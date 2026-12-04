load helpers

setup() {
  setup_repo
  REFREPO="$BATS_TEST_TMPDIR/reference"
  mkdir -p "$REFREPO/base/api" "$REFREPO/base/docs" "$REFREPO/qa-stage/qa/test-reports/pets" "$REFREPO/qa-stage/e2e"
  echo api > "$REFREPO/base/api/main.py"; echo arch > "$REFREPO/base/docs/ARCHITECTURE.md"
  echo r > "$REFREPO/qa-stage/qa/test-reports/pets/index.html"; echo t > "$REFREPO/qa-stage/e2e/list.spec.ts"
  echo '[{"title":"API","labels":["role:backend"],"stage":"plan","description":"## Acceptance Criteria\n- a"},
         {"title":"Add screen","labels":["role:frontend"],"stage":"plan","description":"## Acceptance Criteria\n- b"},
         {"title":"List screen","labels":["role:frontend"],"stage":"team","description":"## Acceptance Criteria\n- c"},
         {"title":"E2E","labels":["role:qa"],"stage":"qa","description":"## Acceptance Criteria\n- d"}]' > "$REFREPO/backlog.json"
  git -C "$REFREPO" init -q -b course-fast && git -C "$REFREPO" add -A && git -C "$REFREPO" commit -q -m ref
  export COURSE_FAST_URL="$REFREPO"
  git init -q --bare "$BATS_TEST_TMPDIR/origin.git"
  git remote add origin "$BATS_TEST_TMPDIR/origin.git" && git push -q origin develop
  mkdir -p course && cp -R "$COURSE_DIR/fast" course/fast && git add course && git commit -qm fast && git push -q origin develop
}

bead() { beads_json | jq -r --arg t "$1" ".[] | select(.title == \$t) | $2"; }
beads_json() { br list --all --json --limit 0 | jq '.issues // .'; }

@test "start records the track and sets the status line without dropping other settings" {
  mkdir -p .claude && echo '{"enabledPlugins":{"x@y":false}}' > .claude/settings.local.json
  run "$COURSE_DIR/fast.sh" start
  [ "$status" -eq 0 ]
  [ "$(cat progress/track)" = fast ]
  [ -s progress/fast-start ]
  s=.claude/settings.local.json
  [ "$(jq -r '.enabledPlugins["x@y"]' $s)" = false ]
  [ "$(jq -r .statusLine.refreshInterval $s)" = 1 ]
  [ "$(jq -r .spinnerTipsOverride.label $s)" = MAD ]
  [[ "$(jq -r '.hooks.SessionStart[0].hooks[0].command' $s)" == *session-start.sh* ]]
}

@test "plan loads the base, closes earlier stories, leaves one open and pushes" {
  run "$COURSE_DIR/fast.sh" plan
  echo "$output"
  [ "$status" -eq 0 ]
  [ "$(cat api/main.py)" = api ]
  [ "$(bead API .status)" = closed ]
  [ "$(bead 'List screen' .status)" = open ]
  [ "$(bead E2E .status)" = open ]
  [ "$(git rev-parse HEAD)" = "$(git --git-dir="$BATS_TEST_TMPDIR/origin.git" rev-parse develop)" ]
  [ "$(jq -r .status progress/checks/S04.json)" = fast-forwarded ]
  run br ready --json
  [[ "$output" != *'"E2E"'* ]]
}

@test "plan loads the dotnet folder when that stack is chosen" {
  mkdir -p "$REFREPO/dotnet/base/api" "$REFREPO/dotnet/qa-stage/e2e"
  echo cs > "$REFREPO/dotnet/base/api/Program.cs"; echo t > "$REFREPO/dotnet/qa-stage/e2e/x.spec.ts"
  jq '[.[] | .title |= "Net " + .]' "$REFREPO/backlog.json" > "$REFREPO/dotnet/backlog.json"
  git -C "$REFREPO" add -A && git -C "$REFREPO" commit -q -m dotnet
  run "$COURSE_DIR/fast.sh" plan dotnet
  echo "$output"
  [ "$status" -eq 0 ]
  [ "$(cat api/Program.cs)" = cs ]
  [ ! -e api/main.py ]
  [ "$(cat progress/stack)" = dotnet ]
  [ "$(bead 'Net List screen' .status)" = open ]
  br close "$(bead 'Net List screen' .id)" >/dev/null
  run "$COURSE_DIR/fast.sh" qa
  [ "$status" -eq 0 ]
  [ -f e2e/x.spec.ts ]
}

@test "plan refuses a stack the reference repo does not have" {
  run "$COURSE_DIR/fast.sh" plan dotnet
  [ "$status" -eq 1 ]
  [[ "$output" == *"no dotnet version"* ]]
}

@test "plan refuses twice" {
  "$COURSE_DIR/fast.sh" plan
  run "$COURSE_DIR/fast.sh" plan
  [ "$status" -eq 1 ]
  [[ "$output" == *"already loaded"* ]]
}

@test "qa loads QA's suite and report and closes the QA story" {
  "$COURSE_DIR/fast.sh" plan
  run "$COURSE_DIR/fast.sh" qa
  [ "$status" -eq 1 ]
  [[ "$output" == *"not closed yet"* ]]
  br close "$(bead 'List screen' .id)" >/dev/null
  run "$COURSE_DIR/fast.sh" qa
  echo "$output"
  [ "$status" -eq 0 ]
  [ -f qa/test-reports/pets/index.html ]
  [ -f e2e/list.spec.ts ]
  [ "$(bead E2E .status)" = closed ]
}

@test "status line shows the step and the team's activity" {
  mkdir -p .claude progress/checks && echo '{}' > .claude/settings.json && echo fast > progress/track
  echo '{"status":"fast-forwarded"}' > progress/checks/S04.json
  date +%s > progress/fast-start; echo '2 1' > progress/.statusline-cache
  run bash -c "course/fast/statusline.sh | sed 's/\x1b\[[0-9;]*m//g'"
  [[ "$output" == *"3/5 Team run"*"1 in progress, 2 PRs open"* ]]
}

@test "status line is empty on the full course" {
  mkdir -p progress && echo full > progress/track
  run course/fast/statusline.sh
  [ "$status" -eq 0 ] && [ -z "$output" ]
}

@test "session banner names the current step" {
  mkdir -p progress && echo fast > progress/track
  run course/fast/session-start.sh
  [ "$(jq -r .systemMessage <<<"$output")" = 'MAD Fast Track · step 1/5: Set up MAD · say "continue" or type /course' ]
}
