# Unified SE Demo Environment ("Quackin Time"): Current State, Gaps, and Plan

Date: 2026-12-04 · Owner: Jessy · Status: draft v3 (adds Microsoft 365 findings and the "Quackin Time" Claude chat; see section 7)

## 1. Goal

Evolve the existing `nasa-dashboard` repo (no new repo, no starting over) into the unified SE demo environment: the app plus a small set of hosted instances that any SE can clone or point at to run a repeatable, end-to-end Black Duck demo, with scripted scenarios, a reset button, and a runbook. New automation lives alongside the app in `scenarios/`, `docs/`, and a `Makefile`.

## 2. Current state (verified)

**nasa-dashboard** (`jessyblackducktest/nasa-dashboard`, public; last push 2026-11-17; ~45 commits since 2026-07)
- Flask app on 4 NASA/Open Notify APIs, deliberately vulnerable: pinned-old `requirements.txt`, `package/package.json` (lodash, axios, etc., with a `postinstall` telemetry script), 6 SAST samples in `src/vulnerable/`, hardcoded secret, EOL `python:3.9-slim-buster` Dockerfile, intentionally misconfigured Helm chart in `k8s/`, minimal `api/openapi.yml`, SBOM before/after + VEX samples in `sbomb/`, a malicious-CI example (`.github/workflow-examples/`), SARIF from Signal in `.github/signal-results/`.
- CI (`.github/workflows/polaris.yml`): **only Polaris SAST+SCA is live.** `container-scan` and `blackduck-sca-scan` are `if: false`. `unit-tests` job exists "so Stage 5 (Signal Agentic Fix) has a test run to show."
- History shows Polaris auto-fix PRs (Aug), then reverts: the Fix-PR flow has been exercised.
- Branches not merged: `claude/nasa-panels-revamp`, `feature/apod-download`, `feature/favorites-thumbnails`.

**Existing SE demo infrastructure (Confluence, Sales Engineering space)**
- Demo instances: `coverity|sca|srm|seeker.demo.blackduck.com` (credentials in Keeper); field-test equivalents; `poc.polaris.blackduck.com` for Polaris Assist (page last edited 2026-01 / 2025-07).
- Older pages are stale: Black Duck Sales Hub demo v7.1.2 (2022-2025), a 2022 plan to wipe and refresh the demo environment every Sunday via Puppet.
- Signal: Trial Process (TSR, LLM gateway key, ~$1 per KLOC budget, approvals by Rupert/Lucas), Bridge CLI `--stage signal`, MCP server `@black-duck/mcp-server` (internal Artifactory build 1.2.0-push.x), internal Claude plugin setup (Rapid SAST via Sigma, SCA, fetch issues).
- Open bugs to demo around: UD-16633 (CodeSight project selector resets), UD-17215 (Claude plugin bad Polaris token error is unclear).

**Local machine:** `~/blackduck` has Bridge/IaC scanner artifacts and scan settings; `~/bridge-cli` and `~/detect` exist; CodeSight config lives in `.codesight/` inside a project folder.

## 2b. Prior work found in Microsoft 365 (verified)

- **Your May 20, 2026 plan** (Deliverables Tracker, "Unified Black Duck demo environment plan"): one demo environment with **Polaris and SRM as the control plane, Bridge CLI as the connective tissue, and phased static, dynamic, and platform coverage.** Its follow-up note was "Confirm whether to turn the plan into an implemented reusable environment." This effort is that confirmation. The plan document itself was not found by search (see section 7).
- **`docs/usecase3-demo-runbook.md`** (Nov 2026): a complete, numbered use-case runbook (Use Case 3, Supply Chain Risk and SBOM Blast-Radius) driven through Claude Code / Claude Desktop with the **Black Duck SCA MCP server** against `sca377.poc.blackduck.com`. It pre-seeds `nasa-dashboard` 1.2.3 and 2.0.0 plus a second project `mission-telemetry-utils` (scanned from `package/`), names blast-radius CVE-2026-40175 (axios 0.21.0) with a node-fetch backup, includes Detect flags (`detect.accuracy.required=NONE`, search depth 10), optional remediation-status setup, three prompts, and voiceover. **It exists only in your OneDrive copy, not in the GitHub repo.** Use Cases 1, 2 and others were not found.
- **Two more OneDrive copies of the repo** (`Desktop/nasa-dashboard/` and a nested `nasa-dashboard/nasa-dashboard/`) plus `nasa-dashboard-iac.zip`, and container/IaC artifacts in the Gartner MQ demo folder. These may differ from GitHub.
- **Existing demo videos and scripts (Demo Factory):** Gartner MQ for AST demo script and recordings (SAST, DAST, remediation FixPR, pipeline controls, container, IaC), MCP videos (SBOM inspection, blast radius, SBOM generation), Code Sight developer results and policy evaluation, pipeline security standards, insecure SCM config, IaC, AI-assisted triaged PR demo (Dec 1), VulnOps standalone video (in review), abbreviated reusable demo set (in review), and a OneNote "PR remediation with AI" demo flow. These are the content the scenarios should reproduce live.
- **Other environments in use:** `sca377.poc.blackduck.com` (SCA with MCP), **C.Dev** (Polaris demo/release-asset environment; access fixed Oct 14), `poc.polaris.blackduck.com`, and a separate Jira site `blackduck-polaris.atlassian.net` (project SCRUM) receiving Polaris issues for `Application-Jessy-NASA-Dashboard / NASA-Dashboard / main` (the Jira-ticketing integration demo, with Jon Bettinger).
- **Open items:** Polaris Signal scan GIF was canceled (Signal scan initiation not visible in C.Dev); Dec 3 note to meet Jon Bettinger to review finished videos and agree on future demos and ownership.

## 2c. Origin: "Quackin Time" (prior Claude chat, shared by Jessy, plus OneNote)

Source: the shared Claude chat (64-page PDF) and the OneNote section `Quackin Time.one` (pages: Breakdown, V1.0, V2.0 "worked", Repo Files, Setup GH, dump; last edited May 20-22, 2026). The OneNote pages could not be opened by the connector, so only titles are known. Statements below marked *(from chat, unverified)* were Claude's claims in that chat and have not been checked against current product docs.

**Concept already agreed:** not one scanner, but one environment where every Black Duck scanner runs and reports together, with **Polaris + SRM as the pane of glass** and no new product UI. Bridge CLI is the connective layer. A single GitHub Actions workflow is the entry point.

**Phases already defined (keep these names):**
1. **CI/CD spine:** Polaris + Black Duck SCA + Coverity via the Black Duck Security Scan action and Bridge CLI; PR comments and gates.
2. **Dynamic layer:** BDBA/containers, staging deploy, fAST Dynamic, Seeker, findings into SRM.
3. **Full platform:** Defensics on a schedule, SRM executive dashboard, compliance mapping, documented end-to-end run.
Also layered on top: the AI layer (Code Sight, Signal, Polaris Issue MCP) and three persona workflows (developer, security team, CISO).

**Routing claims *(from chat, unverified)*:** SCA, Coverity, fAST, Code Sight/Signal land in Polaris; Seeker and Defensics land in SRM via API/connector; BDBA/containers in both; SRM can pull from Polaris; no single destination receives everything natively; Defensics-to-SRM and cross-tool correlation (Seeker confirming a Coverity finding) may need custom work. Verify before presenting as fact.

**What was built in that chat:**
- Original sample app **DuckTrack** (Java/Spring Boot) in a planned `bd-unified-demo` repo. You then chose `nasa-dashboard` (Python/Flask) as the real app; DuckTrack is not in use. Decide whether to retire it.
- **Strategy doc, architecture and workflow diagrams (PNG/SVG)**, and a three-tier packaging idea (Developer, AppSec Platform, Enterprise Risk). The tiers are product/GTM thinking, not demo-env scope. Park them.
- **A local Node/Express control-plane app** (`quackin-time-app.zip`, `http://localhost:3000`): credential entry, connection tests for Polaris/GitHub/SCA/Coverity/SRM/Seeker, `workflow_dispatch` scan trigger, run history, findings pulled from Polaris. BDBA, fAST, Defensics are UI-only placeholders. Needs `workflow_dispatch:` added to the workflow (the current `polaris.yml` does not have it). **The zip was not found in any reachable location.**

**Lessons already learned (do not relearn):**
- Polaris tenant URL here is `https://polaris.blackduck.com`; a 401 was an expired or stale token, not the URL or the YAML.
- Scans triggered from the Polaris UI fail for this code-based project; trigger from GitHub Actions or Code Sight and use Polaris to view results.
- Token naming convention: Polaris token names `demo-env-<tool>-<type>` (e.g. `demo-env-polaris-access-token`; the chat used a `quackin-time-` prefix, replaced by this plainer one on Dec 4); GitHub secret names stay as the action expects (`POLARIS_ACCESS_TOKEN`, `BLACKDUCK_API_TOKEN`, `COVERITY_PASSPHRASE`, `SRM_API_KEY`, plus URLs). Code Sight token lives in VS Code settings, not GitHub. Existing Polaris tokens seen in May: `nasa-dash`, `quackin-time-demo`, `jessy-codesight`.
- Coverity streams must exist before a Coverity-via-Connect scan; a `coverity.yaml` may be needed for build capture.
- On-prem tools reach SaaS via outbound HTTPS only; Bridge supports proxy env vars. Defensics is batch-synced.
- Open blockers from May: instance URLs/credentials for Black Duck SCA and Coverity Connect (now partly answered by `sca377.poc` and the `*.demo.blackduck.com` instances), and whether Coverity is on-prem or hosted.

**Phase tracker (reconstructed):** Phase 1 is partly done. Done: repo, Polaris secrets, Polaris SCA+SAST via Actions, PR comments. Not done: standalone Black Duck SCA job (disabled), Coverity Connect scan, `coverity.yaml`, PR gate test on Critical, container scan. Phases 2 and 3: not started.

**OneNote content (read from screenshots, Dec 4):**
- *Breakdown / dump pages* hold the **original scenario spine**, which should become `docs/SCENARIOS.md`:
  - Phase 1 (Core Unified Demo): 1 configure Polaris with a sample app; 2 enable SCA with known-vulnerable dependencies; 3 add Coverity SAST via Bridge CLI (hardcoded secret or SQL injection); 4 add a container scan (BDBA/DHI) on an old base image; 5 show OSS CVE, SAST defect, and container CVE in one Polaris dashboard; 6 apply an SRM risk policy that blocks on Critical, showing the gate fail and the remediation path.
  - Phase 2 (Shift-Left + Runtime): Code Sight + Signal Developer finds the same SCA vuln in the IDE before commit; Signal agentic fix applied in VS Code and confirmed cleared in Polaris; Seeker IAST confirms a Coverity finding as exploitable at runtime, raising priority in SRM; fAST Dynamic API fuzz aggregated with static results.
  - Phase 3 (Full Portfolio): Defensics protocol fuzzing routed to SRM; SRM executive dashboard (aggregate risk across tools, projects, environments); compliance reporting (NIST, SOC 2, CWE Top 25); Bridge CLI as the universal connector for GitHub Actions, Jenkins, and GitLab.
  - Note: these OneNote phases differ slightly from the chat's phases (dynamic layer in 2 vs. Code Sight/Signal in 2). Pick one definition in Session 0; this plan treats the OneNote version as the scenario spine.
- *V1.0 / V2.0 (worked) / Setup GH / Repo Files:* V1.0 is the combined SCA + Coverity + Polaris workflow for `bd-unified-demo`; V2.0 (May 22) is the version that worked for nasa-dashboard (Polaris SCA only, Python 3.11, project `jessy-nasa-dashboard`). The repo has since moved to SAST+SCA on Python 3.9.
- *Creds page:* holds a naming map (Polaris token name to GitHub secret) and many credential values in plain text. **Do not use or copy these.** Recommend rotating any still-live values and moving them to Keeper or a password-protected page.

**Added from the claude.ai export (Dec 4):** read the "Integrating Black Ducks products into one tool" chat (May 4 to Jun 26) and related chats. New facts:
- **Phase definition:** the May 18 chat plan (Phase 1 CI/CD spine, 2 dynamic layer, 3 full platform) is the one `CLAUDE.md` already uses. Recommend adopting it as canonical and keeping the OneNote list only as the scenario spine.
- **Token map agreed in chat (Jun 25, original prefix `quackin-time-`, now `demo-env-`):** `demo-env-polaris-access-token` to `POLARIS_ACCESS_TOKEN`; `demo-env-sca-api-token` to `BLACKDUCK_API_TOKEN`; `demo-env-coverity-passphrase` to `COVERITY_PASSPHRASE`; `demo-env-srm-api-key` to `SRM_API_KEY`; `demo-env-codesight-token` for the Code Sight token. A GitHub secret named after the Polaris token (for example `quackin-time-demo`) should not exist. The SCA names differ from this repo's `BLACKDUCKSCA_*`; resolve in `docs/NAMING.md`.
- **Detect accuracy:** a May 21 chat fix suggested `detect.accuracy.required=LOW` for the pip parse failure; other notes say `NONE`. Verify against current docs.
- **Control-plane app (Jun 26):** built as a local Node/Express app with `.env` credentials, real Polaris connection test, `workflow_dispatch` trigger, run history and findings. It was never pushed anywhere reachable, and the export holds no code for it (the export's artifacts are unrelated). Decision still open: rebuild under `control-plane/`, or drop it.
- **DuckTrack** (Java/Spring Boot, seeded CVEs) was generated as files in the chat and is likewise not in the export. Treat as retired unless you find the zip.
- **Reasoning on hybrid/on-prem:** Coverity and Defensics are the on-prem pieces; all traffic is outbound HTTPS to SaaS (proxy settings via Bridge env vars, unverified).
- **Related but separate work:** Polaris MCP video scripts (four variants) and the Polaris integrations content roadmap from Corey (Jun 22). The scripts can seed MCP scenarios; the roadmap is a content backlog, not demo-env scope.
- The memories file confirms Quackin Time as the active project; other chats in the export are personal and were not read.

**Recurring blocker: credential and variable names differ by product team.** Examples in what has been read: the Polaris action secret `POLARIS_SERVER_URL` vs. a Black Duck auto-generated workflow expecting a `POLARIS_URL` repository variable; Black Duck SCA as `BLACKDUCK_URL`/`BLACKDUCK_API_TOKEN` (OneNote, chat) vs. `BLACKDUCKSCA_URL`/`BLACKDUCKSCA_TOKEN` (this repo); Bridge CLI `BRIDGE_POLARIS_SERVERURL`/`BRIDGE_POLARIS_ACCESSTOKEN` and `BRIDGE_SIGNAL_LLM_KEY`; Signal MCP `BLACKDUCK_MCP_GATEWAY_KEY` in one Confluence page and `BLACKDUCK_MCP_LLM_KEY` in another; Code Sight `CODESIGHT_DESKTOP_TOKEN_SOURCE`. The fix is a single source of truth: **`docs/NAMING.md`**, a table of each credential with its name in every consumer (Action input, Bridge env var, Detect env var, MCP, IDE, GitHub secret/variable), the pinned version it was verified against, and a verified date. Wire nothing new until its row exists.

## 3. Gaps found

Repo / app
1. README says `cp .env.example .env`, but **`.env.example` does not exist.**
2. **No `tests/` directory**, so the unit-test job prints "No tests yet" and Stage 5 (agentic fix with test verification) has nothing to run.
3. `docs/production.md`, `release-candidate.md`, `security-policy.md`, `threat-model.md` and `test-data/exception-example.md`, `jira-ticket-example.md` are **empty (1 byte)**. These look like placeholders for the policy, exception, and Jira-ticket demo beats.
4. "Stage 5" is referenced but **no stage/scenario document exists**. The narrative lives only in your head.
5. `api/openapi.yml` has no params, schemas, or auth, so it is too thin for API scanning.
6. Hosted under a personal GitHub account (`jessyblackducktest`; history shows `jessymcdermott`), with a personal Polaris app name (`jessy-nasa-dashboard`). SEs cannot reasonably adopt that.
7. The Claude session used for this work cannot push to the repo (GitHub app not installed for it).
8. *(Resolved in Session 0, 2026-12-04: the outer OneDrive checkout `Desktop/nasa-dashboard/` is at an older commit, 52ba54c, an ancestor of `main`, with only file-mode differences; the runbook and SBOM exports are now in the repo. Original note follows.)* **The use-case runbook, and likely other recent edits, live only in OneDrive copies.** GitHub `main` (b95673e, Nov 17) and the OneDrive copies (Nov 10 to 17 timestamps) must be reconciled before anything is built. The repo also shows two GitHub owners in history (`jessymcdermott`, `jessyblackducktest`).
9. Scenarios are scattered: use-case runbook (OneDrive), OneNote flow, Gartner scripts, Confluence pages. No single numbered list ties use cases to tools, instances, and seed data.
10a. The control-plane UI (`quackin-time-app`) is not in the repo and its zip could not be found; the workflow lacks `workflow_dispatch`.
10c. No single credential/variable naming map; names differ by team and doc (see 2c). `docs/NAMING.md` does not exist.
10b. Phase numbering exists in two vocabularies (Quackin phases 1-3 and the session plan below). Section 5 maps them.
10. Instance sprawl: SCA at `sca377.poc`, Polaris at C.Dev or `poc.polaris`, Jira at a separate site; the repo CI points at secrets whose targets are not documented.

Stack coverage
| Tool | In demo today? | Gap |
|---|---|---|
| Polaris SAST + SCA | Yes (CI) | Add policy/exception/Jira beats, Polaris Assist |
| Black Duck SCA (Detect) | Disabled | Detect fails to boot against `BLACKDUCKSCA_URL`; secrets need fixing |
| Container scanning | Disabled | Polaris returns 400 for container scans; route to BDBA or Black Duck SCA container scan |
| IaC (Helm) | Chart exists | Not wired into any CI job; README cites Trivy and Detect |
| Signal (CLI, MCP, Claude plugin) | SARIF sample only | No CI stage, no scripted prompts, key/budget process undocumented in repo |
| CodeSight (IDE) | Config only | No scripted IDE walkthrough; known bugs not captured |
| Coverity | None | Add (Coverity on Polaris or standalone demo server) |
| SRM (Code Dx) | None | Aggregation story with SAST+SCA+DAST findings |
| Seeker (IAST) | None | Needs instrumented run of the Flask app |
| BDBA | None | Container/binary demo |
| fastDAST / Continuous Dynamic | None | Needs a deployed, reachable app target |
| Defensics | None | Unconfirmed whether in scope |
| Black Duck MCP / SuperDuck | None | Optional |

SE packaging
- No reset/seed script, no health check, no per-product demo script, no runbook, no ownership/refresh cadence.

## 4. Decisions (Session 0)

Updated 2026-12-04 in Session 0. Status: **Decided** (by Jessy), **Adopted** (follows from `CLAUDE.md` or this plan; overrule if wrong), **Open** (needs Jessy).

| # | Decision | Status | Answer |
|---|---|---|---|
| 1 | Repo home | Decided Dec 4 | Stays at `jessyblackducktest/nasa-dashboard` for now. Transfer or fork to a Black Duck org later; history is kept either way. |
| 2 | Canonical instances | Decided Dec 4 | The instances in `docs/ENVIRONMENTS.md`. URLs still need checking against Confluence before each tool's session. |
| 2b | Hosted app target for Seeker/DAST | Partly decided | Run it more than one way: k8s via the existing Helm chart (primary; also feeds the IaC scan and a Seeker agent in the pod), plus a local container for quick runs. **Open: which cluster or host.** |
| 3 | v1 tool scope | Adopted | v1: Polaris, Black Duck SCA (Detect), Signal + Claude plugin, Code Sight, Coverity, SRM. v2: Seeker, BDBA, fAST Dynamic. Defensics unconfirmed. |
| 4 | Tenant ownership and credentials | **Open** | Who owns each tenant's demo project and its credentials (Keeper folder, rotation). |
| 5 | Control-plane UI | Decided Dec 4 | No custom UI. Polaris + SRM is the only surface; `quackin-time-app` is not rebuilt. |
| 6 | Layout | Adopted | As in `CLAUDE.md`: `scenarios/`, `tests/`, `Makefile`, `docs/` and one workflow per tool at the root; app code and `src/vulnerable/` untouched. |
| 7 | Phase vocabulary | Adopted | Phases 1 CI/CD spine, 2 dynamic layer, 3 full platform (May 18 chat, as in `CLAUDE.md`). The OneNote list is the scenario spine in `docs/SCENARIOS.md`. |
| 8 | Token names | Decided Dec 4 | `demo-env-<tool>-<type>`; map in `docs/NAMING.md`. |
| 9 | DuckTrack | Adopted | Retired; not in use and its files are lost. |

### Open: 2b, which host runs the k8s target

- **Option A, managed cloud cluster (EKS/AKS/GKE) in a Black Duck SE account.** Reachable by SaaS Seeker and fAST Dynamic, so it is the closest to a customer setup. Needs a cloud account owner and has a running cost. Ingress should be IP-allowlisted, since the app is deliberately vulnerable.
- **Option B, local cluster on the SE laptop (kind / k3d / Docker Desktop).** Free and fast to reset, and it still shows the Helm chart and IaC story. Only on-prem or agent-based tools reach it; SaaS fAST Dynamic cannot reach it without a tunnel.
- **Option C, the existing demo infrastructure next to `seeker.demo.blackduck.com`.** Reuses shared SE hosting and gets Seeker wiring for free if that environment already runs agents. Depends on the owners of that environment agreeing, and resets would touch shared hosting.

### Open: 4, tenant ownership

- **Option A, shared SE demo tenants (`*.demo.blackduck.com`, `sca377.poc`) with a dedicated demo-env project and service tokens.** No new tenants, and what SEs see matches what they demo today. Needs the tenant owners' OK, plus a rule for who resets data so SEs don't trample each other.
- **Option B, an SE-owned Polaris tenant (or C.Dev) for this environment, with shared demo instances for the other tools.** Polaris is where most of the demo happens, so owning it allows free resets and policy changes. Means one more tenant to keep licensed and current.
- **Option C, Jessy owns everything for now, with credentials in a personal Keeper folder.** The fastest route through the Dec 22 deadline. It doesn't scale to other SEs, so it would need revisiting at packaging time (Session 7).

## 5. Phased plan

Mapping to Quackin Time phases: Sessions 1-2 finish **Phase 1** (CI/CD spine); Sessions 4-5 and the Code Sight/Signal/MCP work add the AI layer and Polaris/SRM depth; Session 6 is **Phase 2** (dynamic layer); Session 7 packages for SEs and covers the **Phase 3** end-to-end run and SRM executive view. The control-plane UI is optional and slots in after Session 3 if wanted (decision needed).

**Phase 0: Decide and consolidate (Session 0)**
- Reconcile the OneDrive copies with GitHub `main`; bring `docs/usecase3-demo-runbook.md` (and any siblings) into the repo. Locate your May 20 unified-environment plan and the OneNote notebook and merge them into `docs/PLAN.md`.
- Adopt the May architecture as the design rule: Polaris + SRM as control plane, Bridge CLI as the connective layer, phased static / dynamic / platform coverage.
- Answer the five decisions; add this plan to `docs/PLAN.md` in nasa-dashboard on a branch; scaffold `Makefile` and docs; write `docs/SCENARIOS.md` skeleton from your memory of Stages 1-N.

**Phase 1: Fix the baseline (Sessions 1-2)**
- Create `docs/NAMING.md` (credential/variable naming map, verified against the pinned action's `action.yml` and current docs) before touching CI.
- Add `.env.example`, a real `tests/` suite (a few tests that pass before and after a dependency fix), fill the empty docs and test-data files.
- Rewrite `openapi.yml` properly. Merge or delete stale branches.
- Re-enable Black Duck SCA job (fix URL/token) and replace the container job with BDBA / SCA container scan. Wire IaC scan.

**Phase 2: Scenario spine (Session 3)**
- Seed `docs/SCENARIOS.md` from the OneNote Phase 1-3 steps in section 2c, then add the numbered use cases. Start from the existing numbered use cases (Use Case 3 exists) and the Demo Factory videos; map each to a tool, instance, seed data and reset step. Define numbered stages (e.g., 1 commit and scan, 2 PR feedback, 3 triage and policy, 4 exception/Jira, 5 Signal agentic fix with tests, 6 SBOM/VEX before and after, 7 portfolio/SRM view). Each stage: goal, tool, click-path or command, expected result, reset step, known issues.

**Phase 3: Add tools (Sessions 4-6)**
- One session per tool group: Coverity + SRM; Signal (Bridge stage, MCP, Claude plugin with scripted prompts, LLM key handling); Seeker + BDBA + fastDAST (needs hosted target).

**Phase 4: SE-ready (Session 7)**
- `make reset`, `make health`, seed data, runbook, 15-minute / 45-minute run-of-show variants, onboarding checklist, secrets template.

**Phase 5: Sustain**
- Owner list, refresh on each Black Duck/Polaris release (existing Field Readiness checklist already has an SE "update demo" line), quarterly review.

## 6. Working-session cadence (compressed Dec 4 to finish before the holidays)

All sessions 10:00 ET: S0 Mon Dec 8; S1 Tue Dec 9; S2 Thu Dec 11; S3 Mon Dec 15; S4 Tue Dec 16; S5 Wed Dec 17; S6 Thu Dec 18 (stretch: Seeker, BDBA, fastDAST, needs the hosted target); S7 Mon Dec 22 (SE packaging). Dec 19 is buffer. Claude Code can run more than one session a day if you have time; the limits are your decisions and tenant access.

## 7. What I could not see

- OneNote page contents beyond your screenshots, including your May 20 plan text and the "PR remediation with AI" page. The May 18 plan text is recovered from the export (see 2c).
- `quackin-time-app.zip`, DuckTrack, the strategy doc and diagrams: chat outputs not present in the export or on your connected folders. Check `~/Desktop`, `~/Documents`, and the chat's download history.
- Use Cases 1, 2, 4+ runbooks; Copilot history beyond one short session; a dedicated `codesight` repo; `~/.codex`; `~/Desktop/nasa-dashboard.worktrees`.
- The "Testing code with VS Code" chat (194 messages, Mar to May) was only skimmed; it covers the early Code Sight and nasa-dashboard setup.

## 8. Sources

Shared Claude chat PDF (Quackin Time). Microsoft 365: Quackin Time.one (titles only), usecase3-demo-runbook.md, Jessy_Deliverables_Tracker_Master_Updated_2026-12-03.xlsx, Gartner MQ demo folder, Outlook (Polaris Jira weekly digests). Confluence: Product Demo and Testing Environments in EZUpgrade; Black Duck SE Demo Environment; Demo Environments; Signal Enablement; Signal Trial Process; Setting up Claude Plugin - For internal testing; Polaris Assist Demos; Black Duck Product & Platform Cheat Sheet. Jira: UD-16633, UD-17215. Repo: `jessyblackducktest/nasa-dashboard` at commit b95673e.
