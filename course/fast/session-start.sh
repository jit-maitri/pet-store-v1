#!/usr/bin/env bash
# Fast-track banner when a session opens: where the learner is.
root="$(cd "$(dirname "$0")/../.." && pwd)"
[ "$(cat "$root/progress/track" 2>/dev/null)" = fast ] || exit 0
source "$root/course/fast/progress.sh"
fast_step "$root"
if [ "$FAST_STEP" = 6 ]; then msg="MAD Fast Track complete. Say hi for your recap."
else msg="MAD Fast Track · step $FAST_STEP/5: $FAST_NAME · say \"continue\" or type /course"; fi
jq -n --arg m "$msg" '{systemMessage: $m}'
