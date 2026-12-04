load helpers
setup() { setup_repo; mkdir -p docs .claude/skills/mad-project-context .claude/skills/mad-backend-standards; touch .claude/skills/mad-project-context/SKILL.md .claude/skills/mad-backend-standards/SKILL.md; }
arch() { printf '# Architecture: Pets\n\n## Decisions\n%s\n' "$1" > docs/ARCHITECTURE.md; }
STACK=$'### Frontend: Next.js 16\n- **Decision:** Next.js\n### Backend: FastAPI 0.120\n- **Decision:** FastAPI\n'

@test "passes with frontend and backend decisions and an overlay" {
  arch "$STACK"
  run "$COURSE_DIR/checks/S02.sh"; echo "$output"
  [ "$status" -eq 0 ]
  [ "$(jq -r .status progress/checks/S02.json)" = pass ]
}

@test "fails without docs/ARCHITECTURE.md" {
  run "$COURSE_DIR/checks/S02.sh"
  [ "$status" -eq 1 ]; [[ "$output" == *"step 2"* ]]
}

@test "fails without a backend decision" {
  arch $'### Frontend: Blazor\n- **Decision:** Blazor\n'
  run "$COURSE_DIR/checks/S02.sh"
  [ "$status" -eq 1 ]; [[ "$output" == *"Backend"* ]]
}

@test "fails when the architecture holds a credential" {
  arch "$STACK"$'\nkey AKIAABCDEFGHIJKLMNOP\n'
  run "$COURSE_DIR/checks/S02.sh"
  [ "$status" -eq 1 ]; [[ "$output" == *"credential"* ]]
}

@test "fails without stack standards" {
  arch "$STACK"; rm -r .claude/skills/mad-backend-standards
  run "$COURSE_DIR/checks/S02.sh"
  [ "$status" -eq 1 ]; [[ "$output" == *"no stack standards"* ]]
}

@test "passes with frontend standards only" {
  arch "$STACK"; rm -r .claude/skills/mad-backend-standards
  mkdir -p .claude/skills/mad-frontend-standards; touch .claude/skills/mad-frontend-standards/SKILL.md
  run "$COURSE_DIR/checks/S02.sh"
  [ "$status" -eq 0 ]
}
