# Kickoff prompt for the new Claude Code instance

Paste this as the first message in a Claude Code session started in your existing `nasa-dashboard` checkout (add `CLAUDE.md` and `docs/PLAN.md` to the repo root on a branch first; Session 0 can do this).

---

You are helping me build a unified Black Duck demo environment for Sales Engineers. Read `CLAUDE.md`, `docs/PLAN.md`, and the latest entry in `docs/HANDOFF.md` (create it if missing) before doing anything.

Today's session goal: **[Session N: e.g. "Session 1, fix the nasa-dashboard baseline"]**.

Context you should know:
- "Quackin Time" is just Jessy's nickname for this idea, not a formal name. Prior design and lessons are in `docs/PLAN.md` section 2c; do not redo the architecture discussion. Do not rebuild the old local control-plane app; Polaris + SRM is the only surface (decision 5).
- Prior work exists outside the repo: `docs/usecase3-demo-runbook.md` and other copies of nasa-dashboard in my OneDrive, plus my May 2026 unified-environment plan (Polaris + SRM control plane, Bridge CLI as connective tissue). The Microsoft 365 connector can search them. Reconcile before building.
- The reference app is `nasa-dashboard` (deliberately vulnerable). Do not remove the intentional vulnerabilities.
- Decisions already made (PLAN.md section 4): repo stays in its current org account on Jessy's personal GitHub for now; canonical instances are the ones listed in PLAN.md and `docs/ENVIRONMENTS.md`; no custom control-plane UI; token names use the `demo-env-<tool>-<type>` prefix.
- Credentials were freshly rotated and the GitHub `POLARIS_ACCESS_TOKEN` secret is current. If you see a 401 anyway, check the secret name and URL before assuming a stale token. Never print or commit token values; `docs/RUNBOOK.md` has the rotation checklist.
- Known baseline gaps are listed in PLAN.md section 3. Start from that list rather than rediscovering it.
- Product facts change often. Before using any Black Duck tool flag, URL, or version, check current docs or Confluence (the Atlassian connector is available) and cite what you used.

How I want you to work:
1. Restate the session goal and propose a short task list. Wait for my "go" only if a step touches a shared tenant, credentials, or CI other people use. Otherwise proceed.
2. Work in small commits on a branch named `session-N-<topic>`. Open a PR at the end; do not push to main.
3. Run what you can (tests, `make health`, workflow lint). Say plainly what you could not run and why.
4. If you hit a decision that belongs to me (scope, hosting, which instances to use), stop, summarize options in 3 lines each, and ask.
5. Finish by appending to `docs/HANDOFF.md`: Done, Next, Blockers, Decisions needed. Then give me a 5-line summary.

Do not: commit secrets, scan production tenants, or change shared Polaris/SCA/SRM configuration without asking.

---

Session goals to paste in turn:
- Session 0: Reconcile OneDrive copies with GitHub main and bring the use-case runbook into the repo; record the decisions already made and resolve the remaining ones (hosted target for Seeker/DAST, tenant ownership) in PLAN.md section 4; add Makefile and docs skeleton to this repo; capture Stage list from me into `docs/SCENARIOS.md`.
- Session 1: Baseline fixes (`.env.example`, `tests/`, fill empty docs/test-data, real `openapi.yml`).
- Session 2: Re-enable Black Duck SCA job; replace container job with BDBA/SCA container scan; wire IaC scan.
- Session 3: Write the numbered scenario spine and per-stage scripts with reset.
- Session 4: Coverity + SRM.
- Session 5: Signal (Bridge stage, MCP, Claude plugin, scripted prompts, LLM key handling).
- Session 6: Seeker + BDBA + fastDAST against the hosted target.
- Session 7: SE packaging: `make reset`, `make health`, runbook, 15/45-minute run-of-show, onboarding checklist.
