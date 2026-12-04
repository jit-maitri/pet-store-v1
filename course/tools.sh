#!/usr/bin/env bash
# Check the tools the course and a stack need; install the ones that need no admin rights.
# Usage: course/tools.sh check [python|dotnet] | install <tool>
set -euo pipefail

case "$(uname -s)" in
  Darwin) OS=mac ;;
  Linux) OS=linux ;;
  *) OS=other ;;
esac
has() { command -v "$1" >/dev/null 2>&1; }
profile() { case "${SHELL:-}" in */zsh) echo "$HOME/.zshrc" ;; *) echo "$HOME/.bashrc" ;; esac; }
# Add a line to the shell profile once, so new shells (and teammates) find the tool.
add_to_profile() { grep -qxF "$1" "$(profile)" 2>/dev/null || echo "$1" >> "$(profile)"; }

ok_git() { has git; }
ok_python3() { has python3; }
ok_gh() { has gh; }
ok_jq() { has jq; }
ok_br() { has br; }
ok_docker() { has docker && docker info >/dev/null 2>&1; }
ok_node() { has node && [ "$(node -p 'process.versions.node.split(".")[0]')" -ge 24 ]; }
ok_uv() { has uv; }
ok_python() { has uv && uv python find '>=3.12' >/dev/null 2>&1; }
ok_dotnet() { has dotnet && dotnet --list-sdks 2>/dev/null | grep -q '^10\.'; }

# Prints the no-admin install command for a tool on this OS, or nothing.
auto_cmd() {
  case "$1" in
    br) echo 'curl -fsSL "https://raw.githubusercontent.com/Dicklesworthstone/beads_rust/main/install.sh?$(date +%s)" | bash' ;;
    uv) echo 'curl -LsSf https://astral.sh/uv/install.sh | sh' ;;
    python) echo 'uv python install 3.12' ;;
    dotnet) echo 'curl -fsSL https://dot.net/v1/dotnet-install.sh | bash -s -- --channel 10.0 --install-dir "$HOME/.dotnet"' ;;
    node) if [ "$OS" = mac ] && has brew; then echo 'brew install node@24 && brew link --overwrite --force node@24'
          elif [ "$OS" = linux ]; then echo 'curl -fsSL https://fnm.vercel.app/install | bash -s -- --skip-shell && "$HOME/.local/share/fnm/fnm" install 24'; fi ;;
    gh|jq|git) [ "$OS" = mac ] && has brew && echo "brew install $1" ;;
    python3) [ "$OS" = mac ] && has brew && echo "brew install python" ;;
  esac
  return 0
}

# What the learner runs themselves when no-admin install isn't possible.
manual_cmd() {
  case "$1" in
    docker) echo "install Docker Desktop and start it: https://docs.docker.com/get-docker/ (on Windows, turn on WSL integration)" ;;
    git|jq|python3) echo "sudo apt install $1   (macOS: install Homebrew from https://brew.sh, then brew install ${1/python3/python})" ;;
    gh) echo "see https://github.com/cli/cli#installation, then gh auth login" ;;
    node) echo "install Node 24 from https://nodejs.org/" ;;
    *) echo "see the course README" ;;
  esac
}

tools_for() {
  echo git gh jq br python3 docker node
  case "${1:-}" in python) echo uv python ;; dotnet) echo dotnet ;; esac
}

check() {
  local t missing=0
  case "${1:-}" in ""|python|dotnet) ;; *) echo "tools: unknown stack $1 (python or dotnet)" >&2; return 2 ;; esac
  for t in $(tools_for "${1:-}"); do
    if "ok_$t"; then echo "✓ $t"; continue; fi
    missing=1
    if [ -n "$(auto_cmd "$t")" ]; then echo "✗ $t — can install: course/tools.sh install $t"
    else echo "✗ $t — you install it: $(manual_cmd "$t")"; fi
  done
  return $missing
}

install() {
  local t="${1:?usage: course/tools.sh install <tool>}" cmd
  if "ok_$t" 2>/dev/null; then echo "$t is already installed"; return 0; fi
  cmd=$(auto_cmd "$t")
  [ -n "$cmd" ] || { echo "$t needs you: $(manual_cmd "$t")"; return 2; }
  echo "Installing $t: $cmd"
  bash -c "$cmd"
  case "$t" in
    dotnet) add_to_profile 'export DOTNET_ROOT="$HOME/.dotnet"; export PATH="$HOME/.dotnet:$PATH"'
            export DOTNET_ROOT="$HOME/.dotnet" PATH="$HOME/.dotnet:$PATH" ;;
    node) [ "$OS" = linux ] && add_to_profile 'eval "$("$HOME/.local/share/fnm/fnm" env)"' ;;
    uv|br) add_to_profile 'export PATH="$HOME/.local/bin:$PATH"'; export PATH="$HOME/.local/bin:$PATH" ;;
  esac
  if "ok_$t"; then echo "✓ $t installed (new shells pick it up from $(profile))"
  else echo "✗ $t still not found — open a new terminal and run: course/tools.sh check"; return 1; fi
}

case "${1:-}" in
  check) check "${2:-}" ;;
  install) install "${2:-}" ;;
  *) echo "usage: course/tools.sh check [python|dotnet] | install <tool>" >&2; exit 2 ;;
esac
