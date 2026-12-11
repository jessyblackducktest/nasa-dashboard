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

## Session 1: baseline fixes (2026-12-09, branch `session-1-baseline`, PR #32 merged): DONE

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

## Session 2: SCA, container and IaC scans in CI (2026-12-09, branch `session-2-ci-scans`, PR #33)

### Done
- Verified credential and setting names (`docs/NAMING.md`) against `black-duck-security-scan` v2.12.0 `action.yml` and the Detect 12.2.0 docs. Results:
  - The `BLACKDUCK_URL` / `BLACKDUCK_API_TOKEN` vs `BLACKDUCKSCA_*` clash is resolved: the first pair are Detect's env vars, the second are the GitHub secrets the action reads.
  - `detect.accuracy.required=NONE` is valid; `LOW` is not.
  - Confirmed `CONTAINER_SCAN` + `detect.container.scan.file.path`, and `IAC_SCAN` + `detect.iac.scan.paths`.
- New workflows, one per tool, all on `@v2.12.0`, all non-blocking on policy (`mark_build_status: success`), all with `workflow_dispatch` and an `include_diagnostics` switch:
  - `blackduck-sca.yml`: Detect source scan, version `ci-<branch>`.
  - `container-scan.yml`: docker build, `docker save`, Detect `CONTAINER_SCAN`, version `ci-container-<branch>`; `continue-on-error`.
  - `iac-scan.yml`: Detect `IAC_SCAN` on `k8s/`, version `ci-iac-<branch>`; runs on `k8s/` changes; `continue-on-error`.
- `polaris.yml`: removed the two disabled jobs.
- `make scan-sca` / `scan-container` / `scan-iac` now trigger these workflows with `gh workflow run` (works once the workflows are on `main`).
- Decisions (Jessy): CI scans go to the `nasa-dashboard` project with CI-only versions; target server is sca377 once it is back.

### Ran
- `actionlint` (installed via Homebrew, 1.7.12): clean.
- `make -n scan-sca`: resolves the branch.

### Not run / not verified
- The scans themselves: sca377 was down during the session, so the SCA runs on PR #33 are expected to fail at connection. The Black Duck SCA MCP docs search failed for the same reason (SSL check), so docs came from docs.blackduck.com.
- I can't see secret values, so I couldn't confirm `BLACKDUCKSCA_URL` points at sca377.
- Not confirmed from the docs: the IaC licence and Helm support, and whether the server has Secure Container + Match as a Service for container scans.
- `detect.project.version.name` was only partly confirmed (the docs page text was cut off); `detect.project.name` and `detect.python.path` are confirmed.

### Next
- Jessy: when sca377 is back, check `BLACKDUCKSCA_URL` (base URL only) and `BLACKDUCKSCA_TOKEN` point at it, then re-run the PR #33 checks. If Detect still fails to start, run "Black Duck SCA Scan" by hand with `include_diagnostics` on.
- PR #32 merged 2026-12-09; this branch is rebased onto it.
- Session 3: numbered scenario scripts and resets.

### Blockers
- sca377 down; it was also stopped after its end date by Instance Manager. Extend the end date or the instance (and the Use Case 3 data) may be deleted.
- The Instance Manager page shows the CrowdStrike Falcon sensor on that host is not working; the page asks for an IT ticket. That is for Jessy and IT, not this repo.

### Decisions needed
- None blocking. Optional: use the Coverity and Seeker apps on the sca377 POC host (seen on the Instance Manager page) for Sessions 4 and 6 instead of the shared `*.demo` instances.

### Session 2 follow-up: CI failures on PR #33 (2026-12-09)
- **Black Duck SCA, container, IaC (root cause: server down).** sca377 answers `/api/current-version` with HTTP 301 to blackducksoftware.com, an HTML page. Detect follows the redirect and fails at boot with "Expected a com.google.gson.JsonObject but was com.google.gson.JsonPrimitive". Not fixable in the repo. The same error probably explains the July "Detect boot failure".
- **Fix:** `.github/scripts/sca-preflight.sh` runs before Detect in all three workflows. It skips the scan with a warning and job summary when the server isn't a Black Duck SCA API (redirect, HTML, no response or unset URL), and warns if `BLACKDUCKSCA_URL` has a path. A 200 with JSON, or a 401/403, counts as reachable. Tested locally against sca377 (skip) and stub servers (JSON, 401, HTML). It never prints the URL.
- **Container and IaC:** `continue-on-error` moved from job to scan step (job-level still showed red checks); a follow-up step posts a warning when the scan fails.
- **Polaris:** a one-off server error ("createTest response failed with: ClientServiceException:Failed to fetch ILM stream"). The same job passed on main and on this branch minutes before; re-ran it.
- Not fixed: Detect's self-updater logs "FileNotFoundException: /home/runner/tmp (Is a directory)" and carries on with the bundled Detect. Harmless.
- When sca377 is back, the preflight passes and the scans run for real. That's the first true test of the container and IaC licences.

### Session 2 follow-up: sca377 back up, scans still skipped (2026-12-09)
- sca377 is running again (Instance Manager end date now 2026-12-31) and answers `/api/current-version` with Black Duck JSON over https.
- The CI preflight still skipped every scan. It now names the redirect host, which showed the cause: the `BLACKDUCKSCA_URL` secret (last set 2026-07-24) points at **sca273.poc.blackduck.com**, an older instance that redirects to www.blackducksoftware.com. `BLACKDUCKSCA_TOKEN` is from the same date, so it is almost certainly a sca273 token too.
- Fix (Jessy; credential change): create an API token on sca377 (name `demo-env-sca-api-token`), then set `BLACKDUCKSCA_URL` to `https://sca377.poc.blackduck.com` and `BLACKDUCKSCA_TOKEN` to the new token. Then re-run the PR #33 checks.
- Note: Instance Manager shows no for04 backup clone of the sca377 host since it was down on Saturday 2026-12-05.

### Session 2 follow-up: first real scans on sca377 (2026-12-09)
- Secrets now point at sca377 (`BLACKDUCKSCA_URL` set 21:01 UTC, `BLACKDUCKSCA_TOKEN` = `demo-env-sca-api-token` set 21:02 UTC). Server reports 2026.7.0; Detect 12.2.0.
- **Container scan: SUCCESS.** Code location `nasa-dashboard.tar/nasa-dashboard/ci-container-session-2-ci-scans container`, 168 MB, completed. Confirms Secure Container and MaaS work on sca377.
- **IaC scan: SUCCESS.** Code location `k8s/nasa-dashboard/ci-iac-session-2-ci-scans iac`, completed.
- **Source (package manager) scan: FAILURE, server side, twice.** `POST /api/intelligent-persistence-scans` returns 500, then the BDIO upload gets 409; Detect exits 11 (`FAILURE_BLACKDUCK_FEATURE_ERROR`). The code location `nasa-dashboard/ci-session-2-ci-scans bdio` exists with status ERROR and no project version mapped; each attempt is a PACKAGE_MANAGER scan that fails on the server within ~2 s. The same project's bdio scans completed on this server in Sep 2026, so the client config is not the suspect.
- **Root cause (from the sca377 logs, blackduck-scanmatch, 21:04:04 UTC):** `ServerConflictException: Repository value is different than what is stored` in `ProjectApi.findOrCreateProject`. The Black Duck project `nasa-dashboard` stores the repository `https://github.com/jessymcdermott/nasa-dashboard.git` (the repo's old owner, from the Sep 2026 scans); Detect now sends `https://github.com/jessyblackducktest/nasa-dashboard`, so the server refuses to map the package-manager scan to the project. Container and IaC scans don't hit this check, which is why they pass. The server is healthy; nothing needs restarting.
- Next (Jessy, changes a project in sca377): in sca377 open project `nasa-dashboard` > Settings and change its repository URL to `https://github.com/jessyblackducktest/nasa-dashboard`, then delete the ERROR code location `nasa-dashboard/ci-session-2-ci-scans bdio` and re-run the Black Duck SCA Scan check on PR #33.
- **Fixed (2026-12-09):** Jessy updated the `nasa-dashboard` project's repository URL on sca377 to `https://github.com/jessyblackducktest/nasa-dashboard`. The Black Duck SCA Scan re-run (run 48406888806) then succeeded: Detect `Overall Status: SUCCESS`, BOM on project `c1c0ed75-…` version `ci-session-2-ci-scans`. All three Black Duck scans (source, container, IaC) now run for real on sca377.
- Known issue for reset/new instances: if the repo moves or a project is re-created, keep the Black Duck project's repository URL equal to the GitHub remote, or package-manager scans fail with 500/409 ("Repository value is different than what is stored").

## Session 3: scenario spine, scripts and resets (2026-12-09)

### Done
- `scenarios/` with shared helpers (`lib.sh`: confirm-before-write, `--dry-run`/`--yes`, no secret output, Black Duck SCA REST auth) and scripts for Stages 1, 2, 4, 6, 8, 9.
- Make targets: `demo-1`, `demo-2`, `demo-4`, `demo-6`, `seed-6`, `demo-8`, `demo-9`, `reset-1`, `reset-2`, `reset-6`, `reset`; `scan-polaris` now dispatches `polaris.yml`, which gained `workflow_dispatch`. `make help` now lists targets with digits.
- Stage 2 before/after pair: `scenarios/stage-02/before-after/{vulnerable,fixed}.py.txt` (path traversal, CWE-22), kept as `.txt` so scanners ignore them on `main`.
- Resets only touch branches named `demo/stage-*` (narrowed from `demo/*` so Jessy's own branches such as `demo/vulnops` are safe) and only the three Stage 6 demo versions on sca377.
- `docs/SCENARIOS.md`: full entries for all 16 stages; the stage table shows which are scripted.

### Ran
- shellcheck and actionlint: clean. `make check-names`: OK.
- Dry runs: `demo-1`, `demo-2`, `demo-8`, `reset`, `reset-2`. `demo-4` ran for real (read-only).
- Stage 6 preflight, seed, reset and a second (no-op) reset against a local mock of the Black Duck API, plus a bad-token case.

### Not run / not verified
- No live run of `demo-1`, `demo-2` or any reset (I said I'd only dry-run while Jessy was away). First live pass: `make demo-1`, `make demo-2`, then `make reset`.
- Stage 6 scripts against real sca377: no SCA credentials on this Mac (secrets are only in GitHub). The remediation PUT is unconfirmed because the server's REST API guide needs a sign-in. Start with `make demo-6` (read-only), then `make seed-6 ARGS=--dry-run`.
- `make test` locally: no Python env with flask/pytest; CI's `unit-tests` job covers it.

### Next
- Live pass of the scripted stages with Jessy, recording failures in SCENARIOS Known issues.
- Session 4: Coverity + SRM (Stages 3, 7, 13).

### Blockers
- None for Session 3. Stage 6 scripts need `BLACKDUCKSCA_URL`/`BLACKDUCKSCA_TOKEN` in a local `.env` to run.

### Decisions needed
- None.

### Session 3 follow-up: live pass (2026-12-09)
- **Ran live:** `demo-1` (from `DEMO_BASE=session-3-scenarios`), `demo-2` three times (PRs #35, #36, #37), `demo-9`, `reset`, `reset-1`, `reset-2`. All GitHub demo state is cleaned up.
- **Fixed during the pass:** Stage 1 couldn't add its run file (I had gitignored `scenarios/runs/`); Stage 2 lost its template when switching to `main`; failures left the checkout on the demo branch (now an exit trap switches back); reset left local demo branches and exited early under `set -e`. Added `DEMO_BASE` to rehearse before a merge.
- **Worked:** Stage 1 Polaris run green; Stage 9 IaC scan green; resets close PRs and delete remote and local `demo/stage-*` branches only.
- **Failed, needs Jessy:**
  1. **sca377 caps projects at 10 versions.** `nasa-dashboard` has 10 (`ci-main`, `ci-container-*`, `ci-iac-*`, `ci-session-*`, `claude/astrology-natal-chart`), so every new `ci-<branch>` version fails with HTTP 402. Affects Stage 1, every PR's SCA check, and new branches for Stages 8/9.
  2. **Stage 6 seed data is gone from sca377:** `nasa-dashboard` 1.2.3 and 2.0.0 and the `mission-telemetry-utils` project no longer exist.
  3. **Stage 2 gets no Polaris PR comment** (details in SCENARIOS Stage 2 known issues).
- `make setup` now builds `.venv` on Python 3.9 (like CI) with the app's pins and pytest; `make test` uses it: 16 passed locally. It skips `cryptography`, `lxml` and `gunicorn`, which the app and tests don't import and whose old pins need OpenSSL/libxml2 headers on macOS.
- Leftovers on sca377 from the pass: version `ci-container-demo/stage-2-20261209-220538` (made by a PR's container scan).
- **Decision (Jessy, 2026-12-09): separate CI project.** CI scans now go to `nasa-dashboard-ci` on sca377 with six fixed versions (`ci-main`, `ci-branch`, `ci-container-main`, `ci-container-branch`, `ci-iac-main`, `ci-iac-branch`); `nasa-dashboard` keeps the demo data. Recorded in PLAN section 4 (row 11) and `docs/NAMING.md`. Detect creates the project on the first scan.
- **To do (Jessy, on sca377):** delete the old CI versions in `nasa-dashboard` to free the cap: `ci-main`, `ci-session-2-ci-scans`, `ci-session-3-scenarios`, `ci-container-main`, `ci-container-session-2-ci-scans`, `ci-container-session-3-scenarios`, `ci-container-demo/stage-2-20261209-220538`, `ci-iac-main`, `ci-iac-session-2-ci-scans`. Keep `claude/astrology-natal-chart` unless you no longer need it. That leaves room to re-seed 1.2.3 and 2.0.0 for Stage 6.
- **First `nasa-dashboard-ci` scan (2026-12-09):** failed with HTTP 412 "SCM repository must be unique across all BlackDuck projects", because `nasa-dashboard` holds the repo URL. Fixed by excluding Detect's Git detector in `blackduck-sca.yml` (`DETECT_EXCLUDED_DETECTOR_TYPES=GIT`); the next run passed and created the project. Container and IaC scans never send the repo, so they need no change.
- **Done (Jessy, 2026-12-09):** deleted the nine old `ci-*` versions from `nasa-dashboard` on sca377; only `claude/astrology-natal-chart` remains (checked with the SCA MCP), so 9 of 10 version slots are free for the Stage 6 re-seed.

## Stage 6 re-seed on sca377 (2026-12-10)

### Done
- Re-seeded the Use Case 3 data with the SCA MCP `scan` tool (Jessy approved the plan): `nasa-dashboard` 1.2.3 and 2.0.0 from the CycloneDX SBOMs (19 components each), and new project `mission-telemetry-utils` 2.1.4 from `package/` with a generated lockfile (5 components, `follow-redirects` 1.16.0 via axios).
- Verified: CVE-2026-40175 / BDSA-2026-6870 (axios 0.21.0, Critical 9.3) is present with status NEW in all three versions; the backup CVE-2022-0235 too. axios component IDs match the runbook.
- Runbook table updated with the new version IDs and today's counts; SCENARIOS Stage 6 has the re-seed procedure; `sbomb/SBOM_nasa-dashboard_2.0.0_CycloneDX16.cdx.json` added.

### Not run
- `make demo-6` itself (needs `BLACKDUCKSCA_URL`/`BLACKDUCKSCA_TOKEN` in a local `.env`); I checked the same things through the MCP instead.

### Known issues found
- The MCP `scan` call hung 31 minutes on the first import although the server finished it in 3 seconds; afterwards the MCP returned 401 and "Could not connect" until reconnected with `/mcp`. The token itself was valid (sign-in returned 200).
- Black Duck names CycloneDX code locations after the SBOM metadata, not the name passed in.

### Next
- Stage 2 Polaris PR comment; then Session 4 (Coverity + SRM), which needs the instance decision.

## Session 5 prep: Polaris use-case coverage for the video shoot (2026-12-10)

### Done
- `docs/POLARIS-USECASES.md`: every atomic use case from Jessy's Polaris checklist mapped to READY / SEED / UI / VERIFY / BLOCKED, the policies to create, a night-before run order and the POL-01..20 bundle readiness.
- `polaris-showcase.yml` (dispatch only; runs on PRs that change it): Rapid Static, SCA signature, SCA binary, SCA container, second application `jessy-mission-telemetry` (`package/`), SCA Fix PR. Inputs checked against action v2.12.0 source and the Bridge CLI Polaris docs (`SAST_RAPID` needs location `local`).
- `polaris-policy-gate.yml` + Stage 17 (`make demo-17`, `demo-17-fix`, `reset-17`); Stage 18 (`make demo-18`); `make polaris-seed` (showcase on `main` + non-default branch `demo/release-2.0`).
- Intentional JavaScript flaws under `src/vulnerable/javascript/`; Java and Go as `test-data/polyglot/*.txt`, scanned by showcase job `build-required` as project `nasa-dashboard-polyglot`.
- `polaris.yml`: PR scans were stored in Polaris as branch `<n>/merge` (PR #39 log). Now `head_ref` with base branch as parent. Likely cause of Stage 2's missing PR comment.

### First run (PR #40)
- Passed: Rapid Static, signature, `mission-telemetry-utils`.
- Binary and container: "No active concurrent entitlement found for assessmentType: BINARY / CONTAINER". The tenant isn't licensed; this also explains the old container HTTP 400. Both jobs now warn instead of failing.
- Java and Go in the repo made the main full-SAST test fail (Coverity needs a build for compiled languages); moved to `.txt` fixtures and a separate project.

- Second run (after the fixes): all checks green. `nasa-dashboard-polyglot` shows the build-required error as intended; signature now resolves pip packages.
- PR comments: branch name now correct (`session-5-polaris-usecases`, parent `main`), yet still "Could not find sast/sca issues for changes in the current branch". Unsolved.

### Not run
- Policy gate and Fix PR (dispatch/PR only). The Polaris tenant was not inspected (no Polaris token on this Mac).

### Next
- Merge, `make polaris-seed`, create the four policies, rehearse Stage 17 and `make demo-2` (PR comment fix).

### Blockers
- DAST (no reachable hosted target), Secure Tunnel and bulk SCM onboarding (no on-prem SCM, one-account GitHub), Azure Boards (no ADO org), Polaris MCP (Stage 16 not set up).

### Decisions needed
- BINARY/CONTAINER entitlements; DAST target for POL-05; whether org-level policy changes are safe in this Polaris organisation; required check on `main` while filming Stage 17.

## Session 5 follow-up: merged and seeded (2026-12-11)

**Done**
- Merged PR #40 into main (merge commit ca5c5b4).
- Ran `make polaris-seed ARGS=--yes`. All three runs succeeded:
  - Polaris Showcase, scan=all on main (run 48799962451): rapid-sast, companion-project, signature, build-required, binary and container all succeeded. Binary and container pass only because they are continue-on-error, since the tenant has no BINARY/CONTAINER entitlement. Fix PR was skipped by design.
  - Polaris Security Scan on `demo/release-2.0` (run 48799991295).
  - Polaris Showcase rapid-sast on `demo/release-2.0` (run 48799995467).
- Created branch `demo/release-2.0` from main with a plain push (no force).
- Corrected the seed script's closing message: jessy-nasa-dashboard has 5 projects, not 4.

**Not verified**: Nothing has been checked in the Polaris UI or API. There is no local Polaris token, and the repo is public, so tenant inventory must not go to Actions logs or artifacts.

**Next**: Start a full 20-use-case readiness review (Jessy's TPMM brief of 2026-12-11). It needs read access to the tenant, either through a local read token or a UI session Jessy signs into, plus Jessy's classification of the org on `polaris.blackduck.com`: dedicated demo, or shared.

## Session 6: Polaris 20-use-case readiness discovery (2026-12-11)

**Done**
- Read-only discovery (GET only) of the Polaris organisation Jessy chose for filming, using her user API token (registered as `demo-env-polaris-api-token`; created under a non-conforming name, rename at next rotation). The token lives in `~/.config/demo-env/polaris.env`, outside the repo.
- Wrote the full readiness report: matrix, inventory, blockers, recording checklist, summary. It is in `private/polaris-demo-readiness-2026-12-11.md`, which is **git-ignored on purpose**: it holds other teams' tenant data and the repo is public.
- Registered the token name in `docs/NAMING.md`. Added `private/` to `.gitignore`.

**Findings (public-safe)**
- The filming organisation is a **shared** SE org on production SaaS. The GitHub CI secrets write to a **different** Polaris organisation, so the 2026-12-10/11 seeded projects and Stages 17 and 18 are not visible in the filming org.
- Result: 0 Ready (the UI walk-through is not possible from Claude: the browser pane can't open external sites on this install), 17 Partially Ready (data verified via API), 3 Blocked (Assist, triage approval, posture improvement).
- In the filming org, binary, container, DAST and external-analysis tests have all completed. The CI org has no binary or container entitlement.
- Nothing was created or changed in Polaris.

**Next**: Jessy walks the UI per the report's checklist. Decide approval items C-1 to C-6 (project-level policy assignments, daily schedule, report/SBOM generation, new scans, triage writes, reviewer user).

**Decisions needed**: Should the GitHub CI target the filming org (a secret change)? Which of C-1 to C-6 to allow?

**Session 6 update: approved Polaris writes (C-3, C-5) done; C-1 held**
- **Triage (C-5) on Jessy's NASA-Dashboard project:**
  - 1 issue set to-be-fixed.
  - 8 axios issues bulk set to-be-fixed.
  - 1 dismissal request left **pending approval**, so use case 16 can be shown.
- **Side effect:** one triaged issue was linked to Jira with two-way sync. The shared Jira ticket SCRUM-141 moved from To Do to In Review. Check an issue's `bts-key` before triaging.
- **Reports (C-3):** Executive Summary (PDF) and a CycloneDX 1.6 SBOM generated on the same project. Both verified as containing real data.
- **Policy assignment (C-1):** not done. Every candidate policy can open Jira tickets or send email, so it waits on Jessy's choice.
- Every write is logged with an undo step in `private/polaris-change-ledger.md`, which is git-ignored.
- **Readiness:** 19 use cases Partially Ready, 1 Blocked (20, posture improvement). Still 0 Ready until the UI walk-through.
- **C-1 done (later on 2026-12-11).** Jessy confirmed the Polaris filming org is effectively hers, but its Jira is shared.
  - Created issue policy `DEMO-POLARIS-OVERRIDE`: break-the-build only, fix-by critical 3d and high 7d, no tickets or email.
  - Assigned it to her NASA-Dashboard project for the override and reset demo.
  - New fix-by dates appear to wait for the next test. Not verified.

## Session 6 close: CI moved to the filming org; seeded (2026-12-11)

**Done**
- Jessy put a token from the filming org into `POLARIS_ACCESS_TOKEN`. `POLARIS_SERVER_URL` was re-set to the documented `https://polaris.blackduck.com`.
- PR #41 (merged) points all Polaris workflows at the existing `Application-Jessy-NASA-Dashboard / NASA-Dashboard`. That project is this repo, already SCM-onboarded.
- `make polaris-seed` ran. Every test landed in the filming org:
  - NASA-Dashboard on `main` and the new `demo/release-2.0`.
  - Signature, **binary and container** (entitled in this org).
  - The new `jessy-mission-telemetry` application.
  - The polyglot project fails on purpose.
- Fixed: `polaris-showcase.yml` binary job now retries Maven Central downloads (HTTP 429 seen once).
- Fixed: `latest_run_url` no longer reports an older run as the one just started.

**Incident (fixed)**
- OneDrive renamed `test-data/polyglot` and `src/vulnerable/javascript` into `… 2` duplicate folders. A `git commit -a` in df68ce1 then deleted the originals.
- I restored them from main in 9515b78. The duplicates were moved out of the repo.
- Lesson: in this OneDrive folder, commit named paths only, never `-a`.

**Next**
- Jessy walks the Polaris UI per the private readiness checklist.
- Rehearse `make demo-17` and `make demo-17-fix` (policy gate), and `make demo-18` (Fix PR), now against the filming org.
- Use case 20 needs a deliberate dependency fix plus a rescan. A total-issue drop on main after the CI switch reflects scan scope, not remediation.

**Blockers**: none new.

**Decisions needed**: Whether to delete the older CI org's seeded projects (they are in an org Claude can't read).

**Demo 7 (Stage 19) prepared**
- `demo/release-2.0` now carries release-only commits:
  - d43b28d: a new export endpoint in `app.py` with intentional flaws, plus `PyJWT==1.7.1`.
  - An OpenAPI spec update so the unit tests pass.
- Polaris (checked via API after the scan): `main` 133 issues, `demo/release-2.0` 160, with 27 release-only.
  - 7 SAST in `app.py` lines 129–143: command injection CWE-78 ×3, path traversal CWE-22 ×2, weak crypto, unverified signature.
  - 20 SCA in PyJWT 1.7.1, including CVE-2022-29217.
- `polaris-seed.sh` now keeps an existing `demo/release-2.0` instead of trying to fast-forward it.
- OneDrive renamed `src/vulnerable/javascript` into a `… 2` copy a third time. Restored each time. Strongly consider moving the clone out of OneDrive.
