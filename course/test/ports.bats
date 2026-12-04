load helpers

setup() { setup_repo; stub_bin docker 'exit 0'; }

listen() {
  node -e 'require("net").createServer().listen(+process.argv[1],"0.0.0.0",()=>console.log("up"))' "$1" &
  LISTENER=$!; disown; until node -e 'require("net").connect(+process.argv[1],"127.0.0.1").on("connect",()=>process.exit(0)).on("error",()=>process.exit(1))' "$1"; do sleep 0.1; done
}
teardown() { [ -z "${LISTENER:-}" ] || kill "$LISTENER" 2>/dev/null || true; }

@test "check passes and writes nothing when the ports are free" {
  export WEB_PORT=47301 API_PORT=47302 DB_PORT=47303
  run "$COURSE_DIR/ports.sh" check
  echo "$output"
  [ "$status" -eq 0 ]
  [[ "$output" == *"web port 47301 is free"* ]]
  [ ! -e .env ]
}

@test "check names a busy port and use-free moves only that one" {
  export WEB_PORT=47311 API_PORT=47312 DB_PORT=47313
  listen 47312
  run "$COURSE_DIR/ports.sh" check
  [ "$status" -eq 1 ]
  [[ "$output" == *"api port 47312 is in use"* ]]
  run "$COURSE_DIR/ports.sh" use-free
  echo "$output"
  [ "$status" -eq 0 ]
  [ "$(cat .env)" = "API_PORT=47412" ]
}

@test "a container publishing the port is named" {
  export WEB_PORT=47321 API_PORT=47322 DB_PORT=47323
  stub_bin docker '[[ "$*" == *"publish=47321"* && "$*" != *working_dir* ]] && echo other-app-1; exit 0'
  run "$COURSE_DIR/ports.sh" check
  [ "$status" -eq 1 ]
  [[ "$output" == *"web port 47321 is in use by container other-app-1"* ]]
}

@test "use-free keeps other .env lines and the course URLs follow .env" {
  printf 'FOO=bar\nWEB_PORT=47331\n' > .env
  export API_PORT=47332 DB_PORT=47333
  listen 47331
  run "$COURSE_DIR/ports.sh" use-free
  [ "$status" -eq 0 ]
  grep -qx FOO=bar .env && grep -qx WEB_PORT=47431 .env
  unset WEB_PORT
  source "$COURSE_DIR/lib/common.sh"
  [ "$COURSE_WEB_URL" = http://localhost:47431 ]
}
