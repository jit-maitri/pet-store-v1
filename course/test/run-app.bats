load helpers

setup() {
  setup_repo
  mkdir -p course/lib && cp "$COURSE_DIR/lib/common.sh" course/lib/ && cp "$COURSE_DIR/run-app.sh" "$COURSE_DIR/sample-pets.json" course/
  stub_bin node 'exit 0'
  export WEB_PORT=47401 API_PORT=47402 DB_PORT=47403 RUN_APP_TRIES=2
  cat > course/ports.sh <<'S'
#!/usr/bin/env bash
exit "${PORTS_RC:-0}"
S
  chmod +x course/ports.sh
}

@test "starts the app on a fresh database, adds sample pets and prints its URLs" {
  stub_bin docker 'echo "$*" >> "$BATS_TEST_TMPDIR/docker.log"'
  stub_bin curl 'echo "$*" >> "$BATS_TEST_TMPDIR/curl.log"'
  run course/run-app.sh
  echo "$output"
  [ "$status" -eq 0 ]
  [[ "$output" == *"App: http://localhost:47401"* ]]
  [ "$(head -1 "$BATS_TEST_TMPDIR/docker.log")" = "compose --profile app down -v" ]
  grep -q -- "--profile app up -d --build" "$BATS_TEST_TMPDIR/docker.log"
  [ "$(grep -c 'POST' "$BATS_TEST_TMPDIR/curl.log")" -eq 6 ]
}

@test "stops before building when a port is busy" {
  stub_bin docker 'echo called > "$BATS_TEST_TMPDIR/docker.log"'
  PORTS_RC=1 run course/run-app.sh
  [ "$status" -eq 1 ]
  [[ "$output" == *"port is busy"* ]]
  [ ! -e "$BATS_TEST_TMPDIR/docker.log" ]
}

@test "says where to look when the app never answers" {
  stub_bin docker 'exit 0'
  stub_bin curl 'exit 7'
  stub_bin sleep 'exit 0'
  run course/run-app.sh
  [ "$status" -eq 1 ]
  [[ "$output" == *"did not answer"* ]]
}
