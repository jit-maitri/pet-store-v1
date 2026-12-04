# Fast-track step from the repo. Source it; sets FAST_STEP (1-6, 6 = done) and FAST_NAME.
FAST_NAMES=("Set up MAD" "The plan" "Team run" "QA" "Release" "Done")
fast_step() {
  local root="$1" c="$1/progress/checks" s
  passed() { s=$(jq -r .status "$c/$1.json" 2>/dev/null) && [ "$s" = pass ] || [ "$s" = fast-forwarded ]; }
  FAST_STEP=1
  [ -f "$root/.claude/settings.json" ] && [ -d "$root/.beads" ] && FAST_STEP=2
  [ "$FAST_STEP" = 2 ] && passed S04 && FAST_STEP=3
  [ "$FAST_STEP" = 3 ] && passed S05 && FAST_STEP=4
  [ "$FAST_STEP" = 4 ] && passed S06 && FAST_STEP=5
  [ "$FAST_STEP" = 5 ] && passed S07 && FAST_STEP=6
  FAST_NAME="${FAST_NAMES[$((FAST_STEP - 1))]}"
}
