# MAD Petstore

A hands-on course for the MAD Framework. You make the decisions; a MAD agent team builds a small
pet-shop app, reviews it, tests it and releases it, and you run it on your own machine. No cloud
account is needed. Claude guides you through every step, on one of two tracks:

- **Fast track (~30 min):** the plan and most of the app come from a real MAD run; your team
  builds the last screen live, you judge QA's bug and release it.
- **Full course (~3 h):** you choose the stack, plan with `/mad-teams:mad-plan`,
  and the team builds everything.

Claude asks which one when you start.

**What you build:** a web app for the staff of Paws & Co, a pet shop. Staff can list pets by
status (available, pending, sold) and add a pet when one arrives. The app is built from the
[Swagger Petstore](https://petstore.swagger.io/): its pet API, cut down to what the shop needs,
is the contract the team builds to.

## 1. Create your copy

**[→ Create your copy of mad-petstore](https://github.com/new?template_owner=Maitri-Services&template_name=mad-petstore-template)**

Pick your own account as the owner, name the repo, keep it **Private**, leave **Include all
branches** unticked, and click **Create repository**. Use the template; do not fork. If the link shows a 404, ask your
facilitator for access.

## 2. Install Docker

Install [Docker](https://docs.docker.com/get-docker/) and start it. On Windows, use
[WSL 2](https://learn.microsoft.com/windows/wsl/install) with Docker Desktop's WSL integration
turned on, and run every command below inside your WSL terminal. Claude tells you about anything
else you need when a step needs it.

## 3. Clone and prepare

```bash
git clone <your repo URL> && cd <your repo>
git switch -c develop && git push -u origin develop
```

> **New to MAD? Try the MAD Sandbox first.**
> Click through a simulated run of this exact course in your browser: 15–20 min, nothing to install.
>
> **https://maitri-services.github.io/mad-petstore-reference/**

## 4. Start the course

```bash
claude "start"
```

Claude welcomes you, explains the course, and takes you through it one step at a time. It tells
you what to type, explains what was built after each step, and checks your work.

**Lost? Type `/course`.** At any time, even after closing and reopening `claude`, it shows which
steps you have done, where you are now, and the exact command to type next.

The full course goes through these steps (the fast track does 1, 5, 6 and 7, and loads the rest):

1. **Set up MAD**: `/mad-teams:agent-team-setup`
2. **Architecture**: Claude asks for your stack (frontend, backend, database) and writes `docs/ARCHITECTURE.md`
3. **Spec and plan**: `/mad-teams:mad-plan` asks you the questions only you can answer
4. **Beads**: the plan becomes a backlog
5. **Team run**: `/mad-teams:start` shows the work and suggests a team, `/mad-teams:spawn-team` spawns it, `go` starts it; agents build, a reviewer agent reviews every PR
6. **QA**: the QA agent tests the app; you decide which bugs are real
7. **Release**: you merge `develop` into `main`, and only you can

## 5. When you are done

Run the app on your machine. It is on `develop`, and on `main` after the release.

```bash
git checkout develop && git pull
docker compose --profile app up -d --build   # first build takes a few minutes
open http://localhost:3000                   # API at http://localhost:8000 (or the ports in .env)
docker compose --profile app down            # stop it
```

No Docker? Follow the README in `api/` and in `web/`: the team writes the native run steps for the
stack you chose.

---

### For facilitators

- **Checks:** `course/checks/S02.sh` … `S07.sh` grade a stage (exit 0 = pass); `course/checks/check-all.sh [S##]`
  runs them all, or up to a stage. The guide runs them for the learner.
- **Catch-up:** `course/skip.sh S04|S05|S06` fast-forwards a stuck stage from this repo's `course-skip` branch.
- **Fast track:** `course/fast.sh start|plan|qa|retest` loads stages from this repo's `course-fast`
  branch (not copied by "Use this template") and sets the status line, MAD spinner tips and session banner in
  `.claude/settings.local.json`.
- **Run the app:** `course/run-app.sh` builds and starts it and prints the URL; the guide runs it
  at the end of both tracks.
- **Tools:** `course/tools.sh check [python|dotnet]` lists what is missing; `install <tool>` installs
  the ones that need no admin rights (br, uv, Python, .NET SDK, and Node or Homebrew tools).
- **Ports:** `course/ports.sh check|use-free`. The app uses 3000 (web), 8000 (API) and 5432 (db);
  if one is taken, `use-free` writes free ones to `.env`, which compose and the course read.
- **Dashboard:** `(cd course && npm run dashboard)` shows the beads board and PRs on http://localhost:4310.
- **The guide:** `CLAUDE.md` turns the lead session into the course guide; `/course` shows progress.
- **Repo map:** `docs/raw-intent.md` (MAD Stage 1, all the team gets), `contracts/` (API contract,
  original Swagger files, test ids), `prototype/` (static screens), `.claude/skills/mad-*` (project
  rules), `course/` (checks, catch-up, dashboard, seeded bug), `tests/` (contract and reference E2E
  tests), `e2e/` and `.mcp.json` (the QA agent's Playwright workspace), `compose.yaml` (local runtime).
