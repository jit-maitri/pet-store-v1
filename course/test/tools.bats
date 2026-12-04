load helpers

# A PATH with only the basics plus the stubs, so the real machine's tools don't leak in.
setup() {
  mkdir -p "$BATS_TEST_TMPDIR/bin" "$BATS_TEST_TMPDIR/home"
  for t in bash sh env grep sed awk cat uname mkdir head tr dirname chmod printf rm; do ln -sf "$(command -v $t)" "$BATS_TEST_TMPDIR/bin/$t"; done
  export PATH="$BATS_TEST_TMPDIR/bin" HOME="$BATS_TEST_TMPDIR/home" SHELL=/bin/bash
  TOOLS="$COURSE_DIR/tools.sh"
}
stub() { printf '#!/bin/sh\n%s\n' "$2" > "$BATS_TEST_TMPDIR/bin/$1"; chmod +x "$BATS_TEST_TMPDIR/bin/$1"; }
basics() { for t in git gh jq br python3; do stub $t 'exit 0'; done; stub docker 'exit 0'; stub node 'echo 24'; }

@test "check passes when the course and stack tools are there" {
  basics; stub dotnet 'echo "10.0.403 [/x]"'
  run "$TOOLS" check dotnet
  echo "$output"
  [ "$status" -eq 0 ]
  [[ "$output" == *"✓ dotnet"* ]]
}

@test "a missing installable tool points at tools.sh install, a missing app at the learner" {
  basics; rm "$BATS_TEST_TMPDIR/bin/docker"
  run "$TOOLS" check dotnet
  echo "$output"
  [ "$status" -eq 1 ]
  [[ "$output" == *"✗ dotnet — can install: course/tools.sh install dotnet"* ]]
  [[ "$output" == *"✗ docker — you install it: install Docker Desktop"* ]]
}

@test "node older than 24 counts as missing" {
  basics; stub node 'echo 20'
  run "$TOOLS" check
  [ "$status" -eq 1 ]
  [[ "$output" == *"✗ node"* ]]
}

@test "an unknown stack is refused" {
  basics
  run "$TOOLS" check java
  [ "$status" -eq 2 ]
  [[ "$output" == *"unknown stack java"* ]]
}

@test "install refuses tools that need the learner and adds dotnet to the profile" {
  basics; rm "$BATS_TEST_TMPDIR/bin/docker"
  run "$TOOLS" install docker
  [ "$status" -eq 2 ]
  [[ "$output" == *"docker needs you"* ]]
  # The installer is stubbed: curl prints a script that drops a fake SDK into ~/.dotnet.
  stub curl 'echo "mkdir -p \$HOME/.dotnet; printf \"#!/bin/sh\\necho 10.0.1 [x]\\n\" > \$HOME/.dotnet/dotnet; chmod +x \$HOME/.dotnet/dotnet"'
  run "$TOOLS" install dotnet
  echo "$output"
  [ "$status" -eq 0 ]
  grep -q 'DOTNET_ROOT' "$HOME/.bashrc"
}
