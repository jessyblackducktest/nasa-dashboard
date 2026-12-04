# nasa-dashboard as the unified SE demo environment: project instructions for Claude Code

## Purpose
Build and maintain a unified, repeatable Black Duck demo environment for Sales Engineers. This repo (`nasa-dashboard`) is both the reference app, deliberately vulnerable, and the home of the demo automation. We build on the existing repo and history; do not restructure or recreate it. Every tool in the Black Duck stack that we demo should have: wiring (CI/CLI), a scripted scenario, a reset step, and a known-issues note.

Read `docs/PLAN.md` first, then `docs/HANDOFF.md` (latest entry) at the start of every session.

## Nickname and prior decisions
Jessy informally calls the idea **Quackin Time**; it is a nickname, not a formal project, repo or product name. Concept: one environment where every Black Duck scanner runs and reports together, Polaris + SRM as the pane of glass, Bridge CLI as connective tissue, one GitHub Actions entry point. Phases: 1 CI/CD spine, 2 dynamic layer, 3 full platform. See `docs/PLAN.md` section 2c for lessons learned (Polaris UI cannot trigger scans for this project; 401s are stale tokens; token naming convention).
- Polaris token names: `demo-env-<tool>-<type>` (for example `demo-env-polaris-access-token`; older `quackin-time-*` tokens predate this and get renamed only when rotated). GitHub secret names stay as the Black Duck Security Scan action expects. Never put token values in the repo, issues, or PRs, and do not read OneNote credential pages.

- One name per credential: keep `docs/NAMING.md` as the single map of every secret/variable name across Action inputs, Bridge CLI, Detect, MCP, IDE, and GitHub. Check names against the pinned action's `action.yml` and current docs before wiring; docs from different teams disagree.

## Existing assets to reuse (do not rebuild)
- Use Case 3 runbook (SBOM blast radius via Black Duck SCA MCP on `sca377.poc.blackduck.com`; projects `nasa-dashboard` 1.2.3 / 2.0.0 and `mission-telemetry-utils` 2.1.4; CVE-2026-40175 axios 0.21.0). If it is not yet in `docs/`, ask me for it or fetch it from OneDrive via the Microsoft 365 connector.
- Design rule from the May 2026 plan: Polaris and SRM as the control plane, Bridge CLI as connective tissue, phased static / dynamic / platform coverage.
- Demo videos and scripts from the Demo Factory (Gartner MQ, MCP, Code Sight, IaC, FixPR): scenarios should reproduce these live.

## Ground rules
- The app's vulnerabilities are intentional. Never "fix" `src/vulnerable/`, old pinned deps, the Helm misconfigurations, or the hardcoded demo key unless the task is a scripted remediation scenario, and then keep the before/after pair.
- Never commit real secrets. Secrets come from env vars / GitHub secrets / Keeper. Maintain `.env.example` with placeholders only. Never print token values.
- Do not point scans at production tenants. Use the demo/field-test/POC instances listed in `docs/ENVIRONMENTS.md`. Ask before creating or deleting anything in a shared tenant.
- Do not run DAST or fuzzing against anything except the demo app we host.
- Ask before: force-pushing, deleting branches, rotating credentials, changing CI that other people depend on.
- Verify tool versions, flags, and URLs against current Black Duck docs or Confluence before relying on memory; these change every release.

## Working style
- Small commits, one concern each; conventional prefix (`ci:`, `docs:`, `feat:`, `fix:`).
- Every new scenario goes in `docs/SCENARIOS.md` with: goal, tool, steps, expected result, reset, known issues.
- Prefer scripts over instructions (`make reset`, `make health`, `make scan-<tool>`).
- When a demo step fails, record the failure and workaround in the scenario's "Known issues" rather than hiding it.
- End every session by appending to `docs/HANDOFF.md`: Done / Next / Blockers / Decisions needed.

## Tool notes (verify before use)
- Polaris: GitHub Action `blackduck-inc/black-duck-security-scan@v2`; secrets `POLARIS_SERVER_URL`, `POLARIS_ACCESS_TOKEN`; `mark_build_status: success` is intentional.
- Black Duck SCA: Detect; secrets `BLACKDUCKSCA_URL` (base URL only), `BLACKDUCKSCA_TOKEN`. Job was disabled due to a Detect boot failure.
- Signal: Bridge CLI `--stage signal`; needs LLM gateway key (budget approved via the Signal Trial Process); MCP package `@black-duck/mcp-server`; Claude plugin and MCP logs live under `~/.blackduck/mcp`.
- Container scanning: Polaris rejects container scans (HTTP 400); use BDBA or Black Duck SCA container scanning.
- Known product bugs to avoid or narrate: UD-16633 (CodeSight project selector resets), UD-17215 (unclear error on bad Polaris token in Claude plugin).

## Repo layout (target, additive to what exists)
- existing: `app.py`, `src/`, `templates/`, `api/`, `k8s/`, `package/`, `sbomb/`, `test-data/` stay where they are
- new: `tests/`, `scenarios/`, `Makefile`
- `.github/workflows/`: one workflow per tool, all non-blocking on policy findings
- `scenarios/`: scripts per scenario
- `docs/`: add PLAN, SCENARIOS, ENVIRONMENTS, RUNBOOK, HANDOFF next to the existing (currently empty) docs files
- `Makefile`: reset, health, scan-*
- Keep demo automation clearly separated from `src/vulnerable/` so scanner findings on intentional flaws are not confused with automation code
