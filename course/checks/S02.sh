#!/usr/bin/env bash
# S02 Architecture: docs/ARCHITECTURE.md decides the stack, holds no credentials; stack standards generated.
set -euo pipefail
source "$(dirname "$0")/../lib/common.sh"

arch="$COURSE_ROOT/docs/ARCHITECTURE.md"
if [ ! -f "$arch" ]; then
  fail "docs/ARCHITECTURE.md missing: do step 2 (architecture)"
  finish S02 || exit 1
fi
for layer in Frontend Backend; do
  grep -qiE "^#+ *$layer" "$arch" || fail "ARCHITECTURE.md has no '### $layer' decision: do step 2 (architecture)"
done
if grep -qE 'AKIA[0-9A-Z]{16}|aws_secret_access_key|-----BEGIN [A-Z ]*PRIVATE KEY' "$arch"; then
  fail "ARCHITECTURE.md contains what looks like a credential: remove it"
fi
sk="$COURSE_ROOT/.claude/skills"
[ -f "$sk/mad-backend-standards/SKILL.md" ] || [ -f "$sk/mad-frontend-standards/SKILL.md" ] || fail "no stack standards: accept /mad-teams:create-project-overlay in step 2"
finish S02
