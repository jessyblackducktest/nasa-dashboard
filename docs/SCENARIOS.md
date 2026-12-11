# Demo scenarios

The numbered scenario spine for the SE demo environment. Every scenario uses the same template: goal, tool, steps, expected result, reset, known issues. Scripts live in `scenarios/` and are run with `make` targets once they exist.

Status: Session 3 (2026-12-09). **Jessy approved this stage list as the starting spine on Dec 4.** It merges the OneNote scenario spine (PLAN 2c) with the stage outline in PLAN section 5. Stages 1, 2, 4, 6, 8 and 9 have scripts (`make demo-N`) and resets; the rest have full entries that name the session that builds them.

**How to run a stage:** `make demo-N`. Anything that writes to GitHub or a Black Duck instance is listed first and asks before it acts: add `ARGS=--dry-run` to only list, `ARGS=--yes` to skip the prompt. `make reset` undoes every scripted stage. Scripts only create or delete branches named `demo/stage-*` and only change the three Stage 6 demo versions on sca377.

Phase names follow `CLAUDE.md`: 1 CI/CD spine, 2 dynamic layer, 3 full platform. The AI layer (Code Sight, Signal, MCP) runs across phases.

## Stage list (approved starting spine)

| # | Stage | Phase | Tools | Status |
|---|---|---|---|---|
| 1 | Commit and scan: Polaris SAST + SCA from GitHub Actions | 1 | Polaris, Black Duck SCA | Scripted: `make demo-1`, `make reset-1` |
| 2 | PR feedback: PR comments and Fix PRs | 1 | Polaris | Scripted: `make demo-2`, `make reset-2` |
| 3 | Triage and policy: SRM policy blocks on Critical, then the remediation path | 1 | Polaris, SRM | Not built |
| 4 | Exception and Jira ticket | 1 | Polaris, Jira (`blackduck-polaris.atlassian.net`) | Guided: `make demo-4` (read-only) |
| 5 | Signal agentic fix with test verification | AI | Signal, Code Sight, `unit-tests` job | Unblocked: `tests/` has 16 mocked tests that pass before and after a fix |
| 6 | SBOM / VEX before and after; SBOM blast radius (Use Case 3) | 1 | Black Duck SCA + MCP | Scripted: `make demo-6`, `make seed-6`, `make reset-6` |
| 7 | Coverity SAST via Bridge CLI (SQL injection / hardcoded secret) | 1 | Coverity | Not built (Session 4) |
| 8 | Container scan of the EOL base image | 1 | Black Duck SCA container scan | Scripted: `make demo-8`; passing on sca377 since 2026-12-09 |
| 9 | IaC scan of the Helm chart | 1 | Black Duck SCA IaC scan | Scripted: `make demo-9`; passing on sca377 since 2026-12-09 |
| 10 | Shift left: Code Sight finds the same SCA issue in the IDE | AI | Code Sight | Config only; mind UD-16633 |
| 11 | Seeker IAST confirms a static finding at runtime | 2 | Seeker, SRM | Needs hosted target |
| 12 | fAST Dynamic API scan aggregated with static results | 2 | fAST Dynamic, SRM | Needs hosted target; `api/openapi.yml` is ready |
| 13 | Portfolio view: SRM executive dashboard across tools | 3 | SRM | Not built |
| 14 | Compliance reporting (NIST, SOC 2, CWE Top 25) | 3 | SRM / Polaris | Not built |
| 15 | Defensics protocol fuzzing into SRM | 3 | Defensics | Placeholder: out of v1 (PLAN decision 3) |
| 16 | Polaris Issue MCP: Claude queries Polaris findings in plain language | AI | Polaris Issue MCP, Claude | Not built (Session 5); source: Polaris MCP video scripts |
| 17 | Policy enforcement in CI/CD: PR fails the Polaris policy gate, fix, re-run passes | 1 | Polaris | Scripted: `make demo-17`, `make demo-17-fix`, `make reset-17`; needs the PR gate policy in Polaris |
| 18 | Polaris SCA Fix PR (max count, short/long-term upgrade guidance) | 1 | Polaris | Scripted: `make demo-18`; first live run pending |
| 19 | Findings across branches (main vs demo/release-2.0) | 1 | Polaris | Seeded: release-only commit d43b28d; scan with `gh workflow run polaris.yml --ref demo/release-2.0` |

## Scenario template

```
## Stage N: <name>
- Goal:
- Tool / instance:
- Seed data:
- Steps (command or click path):
- Expected result:
- Reset (`make reset-N`):
- Known issues:
```

## Stage 1: Commit and scan

- Goal: show that one commit starts SAST and SCA from the developer's normal workflow, with results in Polaris and Black Duck SCA a few minutes later.
- Tool / instance: Polaris (`polaris.blackduck.com`, app `Application-Jessy-NASA-Dashboard`, project `NASA-Dashboard`) via `polaris.yml`; Black Duck SCA (sca377) via `blackduck-sca.yml`.
- Seed data: the app as it is on `main` (intentional flaws in `src/vulnerable/`, old pinned deps).
- Steps: `make demo-1`. It creates `demo/stage-1-<time>` from `main`, commits one line to `scenarios/runs/stage-1.txt`, pushes, and starts both workflows on that branch with `workflow_dispatch`. It prints the run links.
- Expected result: both runs green (policy findings don't block, by design). Polaris shows the branch `demo/stage-1-<time>` with SAST and SCA issues; sca377 shows project `nasa-dashboard-ci`, version `ci-branch` (shared by every non-main branch and PR).
- Reset (`make reset-1`): deletes the `demo/stage-1-*` branches on GitHub.
- Known issues:
  - The reset leaves the Polaris branch and the sca377 version behind; delete them in the UIs if they pile up. Scans started from the Polaris UI fail for this project (PLAN 2c), so always start from GitHub.
  - Needs `polaris.yml` with `workflow_dispatch`, which reaches `main` with the Session 3 PR. Before that merges, rehearse with `DEMO_BASE=session-3-scenarios make demo-1`.
  - sca377 licence allows 10 versions per project. Per-branch versions hit it on the 2026-12-09 live pass (HTTP 402 "'Number of versions per project' is beyond its licensed limit"). Fixed the same day: CI now writes to its own project `nasa-dashboard-ci` with six fixed versions (`docs/NAMING.md`). Don't add per-branch versions back.

## Stage 2: PR feedback

- Goal: show a developer getting security feedback on their own PR: Polaris comments on the new flaw before merge.
- Tool / instance: Polaris PR comments (`polaris_prComment_enabled: true` in `polaris.yml`); the other PR checks run too.
- Seed data: `scenarios/stage-02/before-after/vulnerable.py.txt` (path traversal, CWE-22) and its fix `fixed.py.txt`. They are `.txt` on `main` so scanners don't report them there.
- Steps: `make demo-2`. It creates `demo/stage-2-<time>`, copies the vulnerable file to `src/vulnerable/demo_pr_path_traversal.py`, pushes, and opens a PR to `main` with the `demo` label. Open the PR and wait for the Polaris comment. For the "after" half, show `fixed.py.txt` (or push it to the same branch).
- Expected result: within about 5 minutes Polaris comments on the PR with the CWE-22 finding in the new file; checks stay green.
- Reset (`make reset-2`): closes open PRs from `demo/stage-2-*` with a comment and deletes those branches.
- Known issues:
  - Polaris Fix PRs (the `BDPR-*` PRs from August) open against `main` on their own schedule and are not part of this script; close them by hand if they appear during a demo.
  - Never merge a demo PR. If one is merged by mistake, revert the merge commit.
  - **Likely cause found (2026-12-10):** `polaris.yml` sent `github.ref_name` as the Polaris branch, which on PRs is `<n>/merge` (PR #39's log: `polaris.branch.name = 39/merge`), so Polaris never saw the PR's own branch. It now sends `github.head_ref` and the base branch as parent (confirmed on PR #40), **but PR #40 still got no comment**: same "Could not find sast issues for changes in the current branch" although it adds four JS flaws. Branch naming was not the cause; next step is the Polaris UI / support.
  - **No Polaris PR comment yet (live pass 2026-12-09, PRs #35–#37).** The PR-comment step ran with `CRITICAL,HIGH,MEDIUM` but logged "Could not find sast issues for changes in the current branch", even after the flaw was changed to read its file name from `flask.request`. Next: check in the Polaris UI whether the PR branch's SAST test found CWE-22 in `src/vulnerable/demo_pr_path_traversal.py`. If it did, the problem is how Polaris matches "changes in the branch"; if not, pick a flaw Polaris already reports on `main` (for example the `pickle` or `yaml.load` patterns).

## Stage 3: Triage and policy

- Goal: show a release blocked by policy on a Critical finding, then the path to remediation.
- Tool / instance: Polaris policy and SRM (`srm.demo.blackduck.com`).
- Seed data: `docs/security-policy.md` (Critical blocks release), `test-data/policy-violation.md` (urllib3 1.26.5).
- Steps: to be written in Session 4 with SRM.
- Expected result: the policy view shows the violation; the release is marked blocked.
- Reset: to be defined in Session 4.
- Known issues: CI uses `mark_build_status: success` on purpose, so the gate is shown in Polaris/SRM, not as a red build.

## Stage 4: Exception and Jira ticket

- Goal: show the governance path: a finding that can't be fixed now gets a time-boxed exception and a tracking ticket.
- Tool / instance: Polaris issue view and its Jira integration (`blackduck-polaris.atlassian.net`, project SCRUM, `docs/ENVIRONMENTS.md`).
- Seed data: `docs/security-policy.md`, `test-data/policy-violation.md`, `test-data/exception-example.md` (EXC-0001), `test-data/jira-ticket-example.md`.
- Steps: `make demo-4` checks the fixtures and prints the talk track; the clicks happen live in Polaris and Jira.
- Expected result: the urllib3 issue in Polaris links to a Jira ticket shaped like the fixture; the exception record matches EXC-0001.
- Reset: none for the script (it creates nothing). If you change an issue's triage status live, set it back in Polaris.
- Known issues: the Jira site is shared; don't create tickets there outside a demo. The exact Polaris click path for the Jira link is not verified yet (Session 7 run-of-show).

## Stage 5: Signal agentic fix with test verification

- Goal: Signal proposes a fix for an intentional flaw and the `unit-tests` job proves behaviour didn't change.
- Tool / instance: Signal via Bridge CLI `--stage signal`, Code Sight, the `unit-tests` job in `polaris.yml`.
- Seed data: `src/vulnerable/` plus the 16 mocked tests in `tests/`.
- Steps: to be written in Session 5 (needs the Signal LLM gateway key).
- Expected result: a fix PR whose checks include passing unit tests.
- Reset: close the fix PR and delete its branch (to be scripted with Session 5).
- Known issues: keep the before/after pair; never merge the fix to `main`.

## Stage 6: SBOM blast radius (Use Case 3)

- Goal: show an AppSec analyst finding every project version affected by one CVE, in plain language, through Claude and the Black Duck SCA MCP server.
- Tool / instance: Black Duck SCA MCP on `sca377.poc.blackduck.com` (`docs/ENVIRONMENTS.md`).
- Seed data (re-seeded 2026-12-10; IDs in the runbook): projects `nasa-dashboard` 1.2.3 and 2.0.0, and `mission-telemetry-utils` 2.1.4; CVE-2026-40175 (axios 0.21.0), backup CVE-2022-0235 (node-fetch 2.6.0).
- Steps:
  1. `make demo-6`: read-only preflight. Confirms the three versions exist on sca377 and still contain CVE-2026-40175, then prints the prompts.
  2. Optional before recording: `make seed-6` sets the runbook's status spread (1.2.3 REMEDIATION_REQUIRED, 2.0.0 UNDER_INVESTIGATION, mission-telemetry-utils NOT_AFFECTED).
  3. Run prompts 1 to 3 from `docs/usecase3-demo-runbook.md` in Claude with the Black Duck SCA MCP server.
- Expected result: 3 affected versions; 5-component BOM for `mission-telemetry-utils`; SPDX export at `sbomb/SBOM_nasa-dashboard_1.2.3_SPDX23.spdx.json`.
- Reset (`make reset-6`): sets CVE-2026-40175 back to NEW on the three versions. Runs only if `BLACKDUCKSCA_URL` and `BLACKDUCKSCA_TOKEN` are set locally (`.env`).
- Known issues:
  - The runbook says the `nasa-dashboard` BOM comes from 19 direct deps in `requirements.txt`, including Pillow, PyYAML, axios and lodash. Current `requirements.txt` has 13 Python deps (Pillow was removed; PyYAML came back in #28). A rescan from today's repo will not reproduce the pre-seeded BOM. Do not rescan before a demo; the pre-seeded versions stand.
  - Detect needs `detect.accuracy.required=NONE` (verified against Detect 12.2.0 docs on 2026-12-09; `LOW` is not a valid value). CI's SCA scans write to the separate project `nasa-dashboard-ci`, never to `nasa-dashboard`.
  - sca377 is a POC instance with an end date. It was stopped by Instance Manager after its end date (seen 2026-12-09) and restarted by Jessy. If it is deleted, the pre-seeded projects go with it: keep its end date extended before demos.
  - **Re-seeding** (done 2026-12-10, after the versions were found missing on 2026-12-09). No commit has the 19-dependency `requirements.txt` the runbook describes, so the seed comes from the SBOMs:
    1. `nasa-dashboard` 1.2.3: import `sbomb/SBOM_nasa-dashboard_1.2.3_CycloneDX16.cdx.json` (CycloneDX) with the SCA MCP `scan` tool, project group `Black Duck Project Groups`.
    2. `nasa-dashboard` 2.0.0: import `sbomb/SBOM_nasa-dashboard_2.0.0_CycloneDX16.cdx.json`. It is the same component list with only the metadata version changed. Black Duck names a CycloneDX code location after the SBOM's metadata (it ignores the name you pass), so importing the 1.2.3 file into 2.0.0 would move 1.2.3's code location instead of adding one.
    3. `mission-telemetry-utils` 2.1.4: copy `package/package.json` to an empty scratch folder outside the repo, add `"overrides": {"follow-redirects": "1.16.0"}`, run `npm install --package-lock-only --ignore-scripts` (never a plain `npm install`: the `postinstall` script runs the intentionally malicious `telemetry.js`), then source-scan that folder. A folder outside the repo also keeps the scan from claiming the GitHub repo (one repo per project).
    4. Check: CVE-2026-40175 (BDSA-2026-6870) shows as Critical, status NEW, in all three versions.
  - The SCA MCP `scan` tool hung for 31 minutes on the first CycloneDX import even though sca377 finished it in 3 seconds, then the MCP server needed a reconnect (`/mcp`). If a scan seems stuck, check the code location with `search_scans` before re-running.
  - `make seed-6` and `make reset-6` use the REST remediation endpoint (`PUT` on the vulnerable-BOM entry's `_meta.href`, media type `bill-of-materials-6`). They were tested against a mock API only: the server's REST API guide (`/api-doc`) needs a sign-in. Run them with `ARGS=--dry-run` first on a real instance; if the PUT is refused, set the statuses in the UI or through the MCP `update_vulnerability_remediation` tool and record the error here.
  - API note: v8 of `vulnerable-bom-components` (Black Duck SCA 2024.7+) drops `vulnerabilityName` for `vulnerabilityId` (release notes, API enhancements: https://docs.blackduck.com/r/blackduck/latest/black-duck-documentation/api-enhancements.html). The script requests v6 and matches either field.

## Stage 7: Coverity SAST via Bridge CLI

- Goal: show Coverity finding the SQL injection and the hardcoded secret.
- Tool / instance: Coverity Connect (the sca377 host's Coverity or `coverity.demo.blackduck.com`, decided in Session 4).
- Seed data: `src/vulnerable/sql_injection.py`, `src/secrets/hardcoded_secret.py`.
- Steps / Expected result / Reset: Session 4.
- Known issues: the Coverity stream must exist before a scan (PLAN 2c).

## Stage 8: Container scan of the EOL base image

- Goal: show the risk that comes with the base image, not just the app's own dependencies.
- Tool / instance: Black Duck SCA container scanning on sca377 (`container-scan.yml`). Polaris rejects container scans (HTTP 400).
- Seed data: `Dockerfile` on `python:3.9-slim-buster` (EOL).
- Steps: `make demo-8` (or `make demo-8 REF=<branch>`). It runs `container-scan.yml` on the ref and prints the run link.
- Expected result: in about 4 minutes, Detect SUCCESS; sca377 project `nasa-dashboard-ci`, version `ci-container-main` (or `ci-container-branch` for any other ref), with the base image's OS packages and their vulnerabilities.
- Reset: none needed; a re-run writes to the same fixed version.
- Known issues: needs Secure Container and Match as a Service on the instance (both work on sca377, 2026-12-09). The container scan must stay in its own Detect run.

## Stage 9: IaC scan of the Helm chart

- Goal: show infrastructure misconfigurations found next to code and dependency findings.
- Tool / instance: Black Duck SCA IaC scanning on sca377 (`iac-scan.yml`).
- Seed data: the intentionally misconfigured Helm chart in `k8s/`.
- Steps: `make demo-9` (or `make demo-9 REF=<branch>`).
- Expected result: in about a minute, Detect SUCCESS; sca377 project `nasa-dashboard-ci`, version `ci-iac-main` (or `ci-iac-branch`), with misconfiguration findings for `k8s/`.
- Reset: none needed.
- Known issues: the workflow only runs on its own for changes under `k8s/`; use `make demo-9` otherwise.

## Stage 10: Shift left with Code Sight

- Goal: the same SCA issue shown in the IDE before commit.
- Tool / instance: Code Sight in VS Code, token `demo-env-codesight-token`.
- Steps / Expected result / Reset: Session 5.
- Known issues: UD-16633, the project selector resets; re-select the project before the demo.

## Stage 11: Seeker IAST confirms a static finding at runtime

- Goal / Steps: Session 6. Needs the app running on local k3d (`make cluster-up`, `make deploy`).
- Tool / instance: Seeker (sca377 host or `seeker.demo.blackduck.com`), SRM.
- Known issues: no container runtime on the presenter Mac yet (HANDOFF Session 2).

## Stage 12: fAST Dynamic API scan

- Goal / Steps: Session 6, using `api/openapi.yml` (kept in step with the routes by `tests/test_openapi.py`).
- Known issues: SaaS fAST can't reach a local k3d app without a tunnel or the managed-cluster backup (PLAN decision on the hosted target).

## Stage 13: Portfolio view in SRM

- Goal / Steps: Session 7, once Stages 1, 7 and 11 feed SRM.

## Stage 14: Compliance reporting

- Goal / Steps: Session 7 (NIST, SOC 2, CWE Top 25 reports from SRM or Polaris).

## Stage 15: Defensics

- Placeholder: out of v1 (PLAN decision 3).

## Stage 16: Polaris Issue MCP (Claude queries Polaris findings)

- Goal: show a developer or AppSec analyst asking Claude about Polaris findings for `nasa-dashboard` in plain language (what is critical on `main`, where it is, how to fix it) without opening the Polaris UI. It is the Polaris counterpart of Stage 6, which does the same against Black Duck SCA.
- Tool / instance: Polaris Issue MCP server in Claude Code or Claude Desktop, against the Polaris tenant in `docs/ENVIRONMENTS.md`; app `Application-Jessy-NASA-Dashboard`, project `NASA-Dashboard`, branch `main`.
- Seed data: findings from the Stage 1 CI scan (the intentional flaws in `src/vulnerable/`, the hardcoded secret, and old pinned deps).
- Steps: to be written in Session 5 from the Polaris MCP video scripts (four variants, from the claude.ai export; see PLAN 2c). Bring those scripts into the repo first, then turn their prompts into the numbered steps here.
- Expected result: Claude lists and explains Polaris issues that match what the Polaris UI shows for the same branch.
- Reset: none needed if the stage is read-only. If it triages or changes issue status, reset those issues after the demo.
- Known issues:
  - UD-17215: a bad or stale Polaris token in the Claude plugin gives an unclear error. Check the token first (`docs/RUNBOOK.md`).
  - Before Session 5, verify the MCP package name, version and config keys against current docs. `@black-duck/mcp-server` is an internal Artifactory build (PLAN 2), and the `docs/NAMING.md` rows for it are unverified.

## Stage 17: Policy enforcement in CI/CD

- Goal: show Polaris policy deciding a build: a PR adds a vulnerable dependency, the policy gate fails, the developer upgrades, the gate passes.
- Tool / instance: `polaris-policy-gate.yml` (the only Polaris job without `mark_build_status: success`) on `https://polaris.blackduck.com`, project `Application-Jessy-NASA-Dashboard` / `NASA-Dashboard`. It runs only for `demo/stage-17-*` PRs or by hand.
- Seed data: PyJWT 1.7.1 (CVE-2022-29217) added to `requirements.txt` on the demo branch; the fix is PyJWT 2.10.1. Polaris needs a Pull/Merge Request policy that breaks the build on new High+ issues (or a Component policy on PyJWT below 2.4.0), assigned to the project: `docs/POLARIS-USECASES.md`, "Policies to create".
- Steps: `make demo-17` opens the PR. Show the failed "Polaris policy gate" check and the Polaris PR comment. `make demo-17-fix` pushes the upgrade to the same PR; show the re-run passing. Optional hard block: add "Polaris policy gate" as a required check on `main` while filming.
- Expected result: first gate run fails on the policy; after the fix it passes. Other checks stay green throughout.
- Reset (`make reset-17`): closes the PR and deletes `demo/stage-17-*` branches. Remove the required check if you added it.
- Known issues: not run live yet. If the gate passes on the first run, the policy is missing, not assigned, or has no break-the-build action. Merging the fixed PR adds PyJWT 2.10.1 to `main`.

## Stage 18: Polaris SCA Fix PR

- Goal: Polaris opens pull requests that upgrade vulnerable direct dependencies, honouring the max-PR count and upgrade guidance.
- Tool / instance: `polaris-showcase.yml` job `fix-pr` (action inputs `polaris_fixpr_enabled`, `polaris_fixpr_maxCount`, `polaris_fixpr_useUpgradeGuidance`, `polaris_fixpr_filter_severities`), project `Application-Jessy-NASA-Dashboard` / `NASA-Dashboard`, branch `main`.
- Seed data: the pinned-old `requirements.txt` (requests 2.25.1, urllib3 1.26.5, PyYAML 5.3.1, ...).
- Steps: `make demo-18` (defaults `MAX=2`, `GUIDANCE=SHORT_TERM,LONG_TERM`); `make demo-18 MAX=1 GUIDANCE=LONG_TERM` to show the settings. Open the created PRs in GitHub and the resolved issues in Polaris.
- Expected result: up to MAX PRs from Polaris branches against `main`, each bumping one dependency to the recommended version.
- Reset: close the Fix PRs and delete their branches by hand (they are not `demo/` branches, so `make reset` leaves them alone). Never merge them: the old pins are intentional.
- Known issues: not run live yet; Fix PR support for PyPI in Polaris is unverified. Fix PRs from the Polaris UI (component page, bulk action, Component policy) need the GitHub SCM integration connected to this repo.

## Stage 19: Findings across branches

- Goal: show that the same Polaris project holds different findings per branch: a release branch adds flaws that `main` does not have.
- Tool / instance: Polaris, project `Application-Jessy-NASA-Dashboard` / `NASA-Dashboard`, branches `main` (default) and `demo/release-2.0`; scanned by `polaris.yml` (SAST full + SCA package).
- Seed data: commit `d43b28d` on `demo/release-2.0` only. It adds `/api/mission-export` and `/api/mission-export/file` to `app.py`:
  - command injection;
  - path traversal;
  - an MD5 export ID;
  - `jwt.decode(..., verify=False)`;
  - `PyJWT==1.7.1` in `requirements.txt`.

  It is intentionally vulnerable and must never be merged into `main`.
- Steps:
  1. Before recording, open NASA-Dashboard on `main` and film its issues.
  2. Stop recording and switch to `demo/release-2.0` off camera. The branch drop-down also lists a Code Sight branch named after Jessy's email address.
  3. Resume recording and film the issues on `demo/release-2.0`.
  4. Filter or sort so the release-only findings in `app.py` and PyJWT 1.7.1 are visible.
- Expected result: `demo/release-2.0` shows every `main` issue plus the release-only SAST and SCA findings.
- Reset: none needed between takes (read-only). To refresh both branches, use `make polaris-seed`; it keeps an existing `demo/release-2.0` as it is. To remove the difference, revert `d43b28d` on the branch and dispatch `polaris.yml` on it. Do not force-push.
- Known issues: the exact Polaris counts are in the Session 6 handoff. Both branches were identical until 2026-12-11, because the seed fast-forwarded the release branch to `main`.

