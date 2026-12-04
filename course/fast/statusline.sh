#!/usr/bin/env bash
# Fast-track status line: step bar, live team activity and elapsed time. Runs every second.
root="$(cd "$(dirname "$0")/../.." && pwd)"
[ "$(cat "$root/progress/track" 2>/dev/null)" = fast ] || exit 0
source "$root/course/fast/progress.sh"
fast_step "$root"
cache="$root/progress/.statusline-cache"

# Refresh team activity in the background at most every 15 s; never block the line.
age=$(( $(date +%s) - $(stat -f %m "$cache" 2>/dev/null || stat -c %Y "$cache" 2>/dev/null || echo 0) ))
if [ "$age" -gt 15 ] && [ "$FAST_STEP" -ge 3 ] && [ "$FAST_STEP" -le 4 ]; then
  touch "$cache"
  ( cd "$root" && prs=$(gh pr list --state open --base develop --json number --jq length 2>/dev/null || echo 0)
    busy=$(br list --status in_progress --json 2>/dev/null | jq '(.issues // .) | length' 2>/dev/null || echo 0)
    echo "$prs $busy" > "$cache.tmp" && mv "$cache.tmp" "$cache" ) >/dev/null 2>&1 &
fi
read -r prs busy < "$cache" 2>/dev/null || { prs=0; busy=0; }

A=$'\033[38;5;75m' G=$'\033[38;5;71m' D=$'\033[2m' B=$'\033[1m' R=$'\033[0m'
now=$(date +%s); start=$(cat "$root/progress/fast-start" 2>/dev/null || echo "$now")
el=$(( now - start )); clock=$(printf '%d:%02d' $((el / 60)) $((el % 60)))

if [ "$FAST_STEP" = 6 ]; then
  echo "${G}✓${R} ${B}MAD Fast Track${R} ${G}▰▰▰▰▰${R} complete ${D}·${R} ${clock}"; exit 0
fi
bar=""; for i in 1 2 3 4 5; do
  if [ "$i" -lt "$FAST_STEP" ]; then bar+="${G}▰${R}"; elif [ "$i" = "$FAST_STEP" ]; then bar+="${A}▰${R}"; else bar+="${D}▱${R}"; fi
done
work=""
if [ "${prs:-0}" -gt 0 ] || [ "${busy:-0}" -gt 0 ]; then
  frames=(⠋ ⠙ ⠹ ⠸ ⠼ ⠴ ⠦ ⠧ ⠇ ⠏); f="${frames[$((now % 10))]}"
  work=" ${D}·${R} ${A}${f}${R} team working"
  [ "${busy:-0}" -gt 0 ] && work+=": ${busy} in progress"
  [ "${prs:-0}" -gt 0 ] && work+=", ${prs} PR$([ "$prs" -gt 1 ] && echo s) open"
fi
echo "${A}◆${R} ${B}MAD Fast Track${R} ${bar} ${FAST_STEP}/5 ${B}${FAST_NAME}${R}${work} ${D}· ⏱ ${clock}${R}"
