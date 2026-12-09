# Session handoff log

Append one entry per session: Done / Next / Blockers / Decisions needed. Newest at the bottom.

## Session 0: reconcile and scaffold (2026-12-04, branch `session-0-reconcile`): DONE

### Done
- Reconciled the OneDrive copies with GitHub `main` (a413526):
  - `Desktop/nasa-dashboard/nasa-dashboard/` (this checkout) is the live one. It had three untracked files: `docs/usecase3-demo-runbook.md` and two SBOM exports. All three are now committed; the SPDX export moved from the repo root to `sbomb/`, where the runbook says it lives. M365 search finds only this one copy of the runbook.
  - `Desktop/nasa-dashboard/` (outer checkout, remote `jessymcdermott/nasa-dashboard`, which now redirects to `jessyblackducktest/nasa-dashboard`) is at 52ba54c, an ancestor of `main`. Its working tree differs only in file modes (OneDrive permissions), so it holds no unique file content. It has a `.env` (not read) and a worktree at `~/Desktop/nasa-dashboard.worktrees/agents-scan-performance-optimization`, which macOS blocked from being read and whose branch has no commits beyond `main`.
  - Stale remote-tracking refs in the outer checkout hold commits that are no longer on GitHub: 7 `BD-PR-Polaris-*` Fix-PR branches (Jul 17 to 21, one commit each: axios, node-fetch, python-dotenv, requests, urllib3 and two others), `claude/astrology-natal-chart` (6 commits) and `claude/nasa-panels-revamp` (1 commit, still on GitHub). Nothing deleted.
- Rewrote `docs/PLAN.md` section 4 as a decisions table: decided, adopted or open, with three options each for the two open items. Marked gap 8 resolved.
- Added a `Makefile` skeleton: `help`, `health` (local tools, app compiles, env names set or unset, values never printed), `test`, `run`, `lint-workflows`, `reset` and `scan-*` stubs naming their session.
- Added `docs/ENVIRONMENTS.md`, `docs/NAMING.md` (all rows unverified, conflicts flagged) and `docs/SCENARIOS.md` (draft 15-stage list plus Use Case 3 written up in the template).
- Ran: `make help`, `make health` (passes; docker and actionlint missing locally, Polaris env vars unset in this shell), `make test` (no tests yet).

### Not run
- `actionlint`: not installed. No workflow files changed this session.
- No scans and no tenant calls. Instance URLs were not checked against Confluence this session: ENVIRONMENTS.md copies them from PLAN.md and says so.

### Next
- Session 1: `.env.example`, `tests/`, fill the empty docs and test-data files, real `openapi.yml`.
- Before Session 2: verify `docs/NAMING.md` rows for Polaris and Black Duck SCA against the pinned `black-duck-security-scan@v2` `action.yml` and current Detect docs.
- Add `workflow_dispatch` to `polaris.yml` so `make scan-polaris` can trigger a run (it changes shared CI, so ask first).

### Blockers
- Use Case 3 drift: the runbook's pre-seeded `nasa-dashboard` BOM came from a 19-dep `requirements.txt` (with Pillow, PyYAML and others). `main` now has 12 deps, so a rescan will not reproduce the demo data. Recorded under Known issues in SCENARIOS.md.

### Decisions (answered by Jessy, Dec 4, same session)
1. **Hosted target:** local k3d is primary; a managed cloud cluster is a documented, disabled backup until a running cost is approved. Recorded in PLAN 4 (2b) and ENVIRONMENTS.md; `make cluster-up` / `deploy` / `cluster-down` stubs added for Session 6.
2. **Tenant ownership:** Jessy owns all tenants, projects and credentials for now; revisit in Session 7.
3. **Old Fix-PR branches:** ignore.

### Closed out (Dec 4, same session)
- Jessy confirmed every "Adopted" row in PLAN 4 (v1 scope, layout, phase vocabulary, DuckTrack retired). Defensics is out of v1; stage 15 stays a placeholder.
- The 15-stage draft in `docs/SCENARIOS.md` is approved as the starting spine. Added stage 16, Polaris Issue MCP (Claude queries Polaris findings), to be scripted in Session 5 from the Polaris MCP video scripts. Those scripts are not in M365 search or the repo yet; bring them in at the start of Session 5.
- No Session 0 decisions remain open. **Session 0 is done**; next is Session 1 (baseline fixes), once PR #31 is merged.

### New blocker
- k3d needs a container runtime. None is installed (no Docker Desktop, Colima, OrbStack or Rancher Desktop), and neither are `k3d` and `kubectl`. Jessy should install one before Session 6; Docker Desktop also needs a licence check for company use.

## Session 1: baseline fixes (2026-12-09, branch `session-1-baseline`): DONE pending PR review

### Done
- `.env.example`: `NASA_API_KEY=DEMO_KEY`, an empty `OPENAI_API_KEY` for the AI sample, and optional local-scan names from `docs/NAMING.md`. Placeholders only.
- `tests/`: 16 tests, all mocked (no NASA key or network): every API endpoint's behaviour, the AI summary helper, and a guard that `api/openapi.yml` matches the Flask routes and methods. Checked that the tests survive a fix (swapping `yaml.load` for `yaml.safe_load` stays green) and catch a regression (breaking the Mars photo cap goes red). That makes Stage 5 testable.
- Filled the six empty files as labelled demo fixtures: `docs/security-policy.md` (Critical blocks release, exceptions rules), `docs/threat-model.md` (STRIDE table of every intentional flaw, T1 to T12), `docs/production.md` and `docs/release-candidate.md` (match `test-data/risk-comparison.md`), `test-data/exception-example.md` (High in `requests`, time-boxed) and `test-data/jira-ticket-example.md` (Critical `urllib3`, matches `policy-violation.md`). No CVE IDs were invented; the fixtures point at the Polaris finding instead.
- `api/openapi.yml`: full OpenAPI 3.0.3 spec, 7 paths, parameters, schemas, error responses, servers for local and hosted copies, `security: []` (the app has no auth). Validated with `openapi-spec-validator`.
- README: dropped the stale Pillow references, added a test step. `make test` now explains a missing flask/pytest.
- PR #28 (merged Dec 4, after Session 0) added two intentional flaws to `app.py`: shell command injection in `/api/apod-download` and unsafe `yaml.load` in `/api/layout`, with PyYAML 5.3.1 back in `requirements.txt`. Left as is; documented in the threat model (T1, T2) and the spec.

### Ran
- Tests: 16 passed on Python 3.12 with the pinned Flask 2.0.0 / Werkzeug 2.0.1 / PyYAML 5.3.1 / requests 2.25.1 in a scratch venv.
- `make health`: tests/ and .env.example now present.

### Not run
- Python 3.9 (CI's version) was not available locally; the PR's `unit-tests` job is the 3.9 check.
- `actionlint`: still not installed; no workflow changed.
- No scans, no tenant calls.

### Next
- Session 2: re-enable the Black Duck SCA job, replace the container job with BDBA / SCA container scanning, wire the IaC scan. First verify the `docs/NAMING.md` rows for Polaris and Black Duck SCA against the pinned action's `action.yml` and current Detect docs. This changes CI, so confirm with Jessy before pushing.
- Session 7: local setup only works on Python 3.9; lxml 4.6.2 and cryptography 3.3.1 don't install on the 3.12/3.14 interpreters on Jessy's Mac. Add a `make setup` (for example a `uv` venv pinned to 3.9) when packaging for SEs.

### Blockers
- Use Case 3 drift (now 13 deps vs 19 pre-seeded) and the missing container runtime for k3d (Session 6) are unchanged.

### Decisions needed
- None for Session 1.
