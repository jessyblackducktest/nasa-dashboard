# Demo scenarios

The numbered scenario spine for the SE demo environment. Every scenario uses the same template: goal, tool, steps, expected result, reset, known issues. Scripts live in `scenarios/` and are run with `make` targets once they exist.

Status: Session 0 (2026-12-04). **Jessy approved this stage list as the starting spine on Dec 4.** It merges the OneNote scenario spine (PLAN 2c) with the stage outline in PLAN section 5. Session 3 fills in the steps and scripts.

Phase names follow `CLAUDE.md`: 1 CI/CD spine, 2 dynamic layer, 3 full platform. The AI layer (Code Sight, Signal, MCP) runs across phases.

## Stage list (approved starting spine)

| # | Stage | Phase | Tools | Status |
|---|---|---|---|---|
| 1 | Commit and scan: Polaris SAST + SCA from GitHub Actions | 1 | Polaris, Bridge CLI | Live in CI |
| 2 | PR feedback: PR comments and Fix PRs | 1 | Polaris | Exercised in Aug (history) |
| 3 | Triage and policy: SRM policy blocks on Critical, then the remediation path | 1 | Polaris, SRM | Not built |
| 4 | Exception and Jira ticket | 1 | Polaris, Jira (`blackduck-polaris.atlassian.net`) | Integration exists; no script yet; fixtures in `test-data/` and `docs/security-policy.md` |
| 5 | Signal agentic fix with test verification | AI | Signal, Code Sight, `unit-tests` job | Unblocked: `tests/` has 16 mocked tests that pass before and after a fix |
| 6 | SBOM / VEX before and after; SBOM blast radius (Use Case 3) | 1 | Black Duck SCA + MCP | Runbook in repo (`docs/usecase3-demo-runbook.md`) |
| 7 | Coverity SAST via Bridge CLI (SQL injection / hardcoded secret) | 1 | Coverity | Not built (Session 4) |
| 8 | Container scan of the EOL base image | 1 | BDBA or Black Duck SCA container | Disabled (Polaris returns 400) |
| 9 | IaC scan of the Helm chart | 1 | IaC scanner | Not wired |
| 10 | Shift left: Code Sight finds the same SCA issue in the IDE | AI | Code Sight | Config only; mind UD-16633 |
| 11 | Seeker IAST confirms a static finding at runtime | 2 | Seeker, SRM | Needs hosted target |
| 12 | fAST Dynamic API scan aggregated with static results | 2 | fAST Dynamic, SRM | Needs hosted target; `api/openapi.yml` is ready |
| 13 | Portfolio view: SRM executive dashboard across tools | 3 | SRM | Not built |
| 14 | Compliance reporting (NIST, SOC 2, CWE Top 25) | 3 | SRM / Polaris | Not built |
| 15 | Defensics protocol fuzzing into SRM | 3 | Defensics | Placeholder: out of v1 (PLAN decision 3) |
| 16 | Polaris Issue MCP: Claude queries Polaris findings in plain language | AI | Polaris Issue MCP, Claude | Not built (Session 5); source: Polaris MCP video scripts |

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

## Stage 6: SBOM blast radius (Use Case 3)

- Goal: show an AppSec analyst finding every project version affected by one CVE, in plain language, through Claude and the Black Duck SCA MCP server.
- Tool / instance: Black Duck SCA MCP on `sca377.poc.blackduck.com` (`docs/ENVIRONMENTS.md`).
- Seed data: projects `nasa-dashboard` 1.2.3 and 2.0.0, and `mission-telemetry-utils` 2.1.4; CVE-2026-40175 (axios 0.21.0), backup CVE-2022-0235 (node-fetch 2.6.0).
- Steps: `docs/usecase3-demo-runbook.md`, prompts 1 to 3.
- Expected result: 3 affected versions; 5-component BOM for `mission-telemetry-utils`; SPDX export at `sbomb/SBOM_nasa-dashboard_1.2.3_SPDX23.spdx.json`.
- Reset: not scripted yet. If the optional remediation statuses were set, set them back to New.
- Known issues:
  - The runbook says the `nasa-dashboard` BOM comes from 19 direct deps in `requirements.txt`, including Pillow, PyYAML, axios and lodash. Current `requirements.txt` has 13 Python deps (Pillow was removed; PyYAML came back in #28). A rescan from today's repo will not reproduce the pre-seeded BOM. Do not rescan before a demo; the pre-seeded versions stand.
  - Detect needs `detect.accuracy.required=NONE` (verified against Detect 12.2.0 docs on 2026-12-09; `LOW` is not a valid value). CI's SCA scans write `ci-*` versions, never 1.2.3 or 2.0.0.
  - sca377 is a POC instance with an end date. It was stopped by Instance Manager after its end date (seen 2026-12-09) and restarted by Jessy. If it is deleted, the pre-seeded projects go with it: keep its end date extended before demos.

## Stage 16: Polaris Issue MCP (Claude queries Polaris findings)

- Goal: show a developer or AppSec analyst asking Claude about Polaris findings for `nasa-dashboard` in plain language (what is critical on `main`, where it is, how to fix it) without opening the Polaris UI. It is the Polaris counterpart of Stage 6, which does the same against Black Duck SCA.
- Tool / instance: Polaris Issue MCP server in Claude Code or Claude Desktop, against the Polaris tenant in `docs/ENVIRONMENTS.md`; app/project `jessy-nasa-dashboard`, branch `main`.
- Seed data: findings from the Stage 1 CI scan (the intentional flaws in `src/vulnerable/`, the hardcoded secret, and old pinned deps).
- Steps: to be written in Session 5 from the Polaris MCP video scripts (four variants, from the claude.ai export; see PLAN 2c). Bring those scripts into the repo first, then turn their prompts into the numbered steps here.
- Expected result: Claude lists and explains Polaris issues that match what the Polaris UI shows for the same branch.
- Reset: none needed if the stage is read-only. If it triages or changes issue status, reset those issues after the demo.
- Known issues:
  - UD-17215: a bad or stale Polaris token in the Claude plugin gives an unclear error. Check the token first (`docs/RUNBOOK.md`).
  - Before Session 5, verify the MCP package name, version and config keys against current docs. `@black-duck/mcp-server` is an internal Artifactory build (PLAN 2), and the `docs/NAMING.md` rows for it are unverified.

