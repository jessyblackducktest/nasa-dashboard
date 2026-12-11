# Polaris use-case coverage (filming checklist)

Status: 2026-12-10, written the night before the Polaris video shoot. Maps every atomic use case in Jessy's Polaris checklist to what supplies it: repo content and CI (done here), Polaris UI configuration (click work, nothing to commit), or a blocker. The demo bundle map (POL-01 to POL-20) is at the end and does not replace the atomic list.

**First showcase run (PR #40, 2026-12-10):** Rapid Static, signature and the second application passed. Binary and container failed with "No active concurrent entitlement found for assessmentType: BINARY / CONTAINER": the tenant is not licensed for them (this is also the cause of the old HTTP 400). Java and Go in the main project made the whole full-SAST test fail ("Build capture is required ... compiled languages: Go, Java"), so they now live in `test-data/polyglot/*.txt` and get their own project.

**Not checked:** the rest of the Polaris tenant. There is no Polaris token on this Mac, so tenant state (existing policies, SCM integrations, entitlements such as Assist, DAST, Fix PR) is unverified. Rows marked "UI" assume the feature is licensed in the tenant.

> **2026-12-11 update.** The CI now scans into Jessy's filming org. There it targets the existing application `Application-Jessy-NASA-Dashboard` and project `NASA-Dashboard`, instead of creating `jessy-nasa-dashboard`.
> - Binary and container are entitled in that org.
> - The verified 20-use-case readiness review lives in the git-ignored `private/polaris-demo-readiness-2026-12-11.md`; it supersedes the statuses below.

## Status key

| Mark | Meaning |
|---|---|
| READY | Data or flow already in Polaris from the existing CI (`polaris.yml`, application `Application-Jessy-NASA-Dashboard` / `NASA-Dashboard`) |
| SEED | Needs `make polaris-seed` (after this branch is merged to `main`); then READY |
| UI | Configure in the Polaris UI before filming; the data it needs is there |
| VERIFY | Should work, but nothing has proven it yet; rehearse before recording |
| BLOCKED | Missing infrastructure or access; see the reason |

## What was added for this

| Added | Gives you |
|---|---|
| `.github/workflows/polaris-showcase.yml` (dispatch only) | Rapid Static (`SAST_RAPID`, local); SCA signature + package; SCA binary (Log4Shell, Text4Shell, jackson-databind jars from Maven Central); SCA container (EOL Buster image); a second application `jessy-mission-telemetry` (`package/`, JavaScript); SCA Fix PR with max-count and upgrade-guidance inputs |
| `.github/workflows/polaris-policy-gate.yml` | The only Polaris job that fails on policy. Runs for `demo/stage-17-*` PRs or by hand |
| `make demo-17` / `make demo-17-fix` / `make reset-17` | PR adds PyJWT 1.7.1 (CVE-2022-29217), gate fails; fix pushes PyJWT 2.10.1 to the same PR, gate re-runs and passes |
| `make demo-18` | Polaris SCA Fix PRs on `main` (`MAX=2`, `GUIDANCE=SHORT_TERM,LONG_TERM`) |
| `make polaris-seed` | Runs every showcase scan on `main`, creates non-default branch `demo/release-2.0` (parent `main`) and scans it |
| `src/vulnerable/javascript/mission_search.js` | JavaScript flaws in the main project (XSS, eval, command injection, prototype pollution); buildless, so main SAST keeps working |
| `test-data/polyglot/*.txt` + showcase job `build-required` | Java and Go with no build, scanned as project `nasa-dashboard-polyglot`. Polaris fails that test with its build-required message on purpose |
| `polaris.yml` fix | PR scans were recorded in Polaris as branch `<n>/merge` (PR #39 log). Now they use the PR's branch name with `main` as parent (confirmed on PR #40). This did not bring PR comments back |

Polaris layout after seeding:

```
Application-Jessy-NASA-Dashboard (application)
  NASA-Dashboard             SAST full + Rapid Static, SCA package   branches: main (default), demo/release-2.0, PR branches
  nasa-dashboard-signature   SCA signature + package
  nasa-dashboard-binary      SCA binary
  nasa-dashboard-container   SCA container (no entitlement yet, see 2)
  nasa-dashboard-polyglot    SAST of Java + Go without a build (fails on purpose)
jessy-mission-telemetry (application)
  mission-telemetry-utils    SAST + SCA package (axios 0.21.0, lodash 4.17.15, minimist, node-fetch)
```

## Night-before run order

1. Merge this branch to `main` (GitHub dispatches only workflows on the default branch).
2. `make polaris-seed`, then wait 15-20 minutes and check the Actions tab. Note which showcase jobs failed; the container job is the most likely.
3. In Polaris, delete or ignore the old `<n>/merge` branches under `Application-Jessy-NASA-Dashboard` / `NASA-Dashboard` (left by PR scans before the fix) so branch navigation looks clean.
4. Create the four policies in "Policies to create" below and assign them.
5. Rehearse `make demo-17`, `make demo-17-fix`, then `make reset-17`.
6. Run `make demo-18` once to check Fix PRs open; close them after (`gh pr list --json number,headRefName,title` shows them), or leave one open to film.
7. Add labels (for example `demo`, `tier-1`, `customer-facing`) to the applications, projects and the `demo/release-2.0` branch.

## Policies to create (UI)

These are suggestions sized to the seeded data. Assign at project level unless the shot is about inheritance.

| Policy | Type | Rules | Actions | Assign to | Shows violation via |
|---|---|---|---|---|---|
| Demo: Critical and High risk | Issue | 1: SCA issues, severity Critical. 2: SAST issues, CWE-89 or CWE-78. | Notify; break build; fix-by 30 days (Critical), 60 days (High) | Application `Application-Jessy-NASA-Dashboard` / `NASA-Dashboard` (inherits down) | Existing data: PyYAML 5.3.1, axios 0.21.0, `sql_injection.py`, `command_injection.py` |
| Demo: PR gate | Pull/Merge Request | New issues in the PR with severity High or above | Break build; PR comment | Project `Application-Jessy-NASA-Dashboard` / `NASA-Dashboard` | `make demo-17` (PyJWT 1.7.1) |
| Demo: banned components | Component | Component PyJWT below 2.4.0, or any component with a Critical vulnerability | Flag; create Fix PR (if offered) | Projects `Application-Jessy-NASA-Dashboard` / `NASA-Dashboard` and `mission-telemetry-utils` | PyJWT on the Stage 17 branch; axios 0.21.0 |
| Demo: nightly and weekly | Test Scheduling | Daily 02:00 and weekly Sunday 03:00 (off-peak) | Start test | An SCM-onboarded project (see 1 and 3) | Only for projects Polaris can start itself |

Org-level assignment and an organisation default Component policy affect everyone in the Polaris organisation. If others use this tenant, film those clicks without saving, or agree it first.

## 1. Portfolio / application / project / branch

| Use case | Status | Source / notes |
|---|---|---|
| View applications | SEED | Two applications after seeding (plus whatever else the tenant has) |
| Open an application | READY | `Application-Jessy-NASA-Dashboard` / `NASA-Dashboard` |
| Open a project within an application | SEED | Five projects under `Application-Jessy-NASA-Dashboard` / `NASA-Dashboard` (binary and container stay empty without entitlements) |
| Navigate project branches | SEED | `main`, `demo/release-2.0`, PR branches |
| Distinguish default vs. non-default branch | SEED | `main` default; `demo/release-2.0` non-default with parent `main` |
| View latest analysis/results for a branch | READY | |
| Use labels across applications, projects, branches | UI | Run order step 7 |
| Onboard a repository | VERIFY | Polaris SCM integration (GitHub). Scans the Polaris UI starts fail for the CI-created project (PLAN 2c), so onboard into a new application, for example the `testoftest` repo or a fork of `nasa-dashboard` |
| Bulk-onboard repositories | BLOCKED | `jessyblackducktest` has two repos only; needs a GitHub org with several repos |
| Automatically discover repositories | BLOCKED | As above |
| Monitor SCM for changes/new repositories | VERIFY | Turn on in the SCM integration; show by creating a new repo in the account |
| Keep applications/branches synchronized | VERIFY | Same integration |
| Trigger scans from SCM events | VERIFY | SCM-onboarded project only; CI-driven equivalent is READY (push to `main`) |
| Trigger scanning on a pull request | READY | `make demo-2` or `make demo-17` |
| Surface scan results as PR comments | BLOCKED (unsolved) | Still none on PR #40 after the branch-name fix: Polaris logs "Could not find sast issues for changes in the current branch" although the PR adds four JS flaws. Next: open the `session-5-polaris-usecases` branch in Polaris and check whether `mission_search.js` issues show as new vs `main`; raise with Polaris support if they do. For filming, show the issues on the PR branch in Polaris instead |
| Secure Tunnel: onboard on-prem SCM, keep connectivity, monitor, discover | BLOCKED | Needs an on-prem SCM (GitLab, Bitbucket Server or Azure DevOps Server) and the tunnel agent. Not buildable by tomorrow |

## 2. Testing / scanning

| Use case | Status | Source / notes |
|---|---|---|
| Run SAST | READY | `polaris.yml` on every push to `main` |
| Run Rapid Static | SEED | `make scan-polaris-showcase SCAN=rapid-sast` |
| Show SAST results | READY | 6 Python flaws plus the new JavaScript flaws after merge |
| Developer / code-change rapid scanning | SEED | Rapid Static on `demo/release-2.0` and PR branches; also Code Sight / MCP (13) |
| Show language detection metadata | VERIFY | Main project: Python + JavaScript. `nasa-dashboard-polyglot`: Java, Go, JS, Python |
| Show multi-language detection | VERIFY | Same |
| Show scan compatibility warning | SEED | `nasa-dashboard-polyglot` test fails with the compiled-language message (seen in PR #40 log) |
| Show build-required-language guidance | SEED | Same project; check how the Polaris UI shows it before filming |
| Run package-manager analysis | READY | pip in `Application-Jessy-NASA-Dashboard` / `NASA-Dashboard`; npm in `mission-telemetry-utils` (SEED) |
| Run signature analysis | SEED | `nasa-dashboard-signature` |
| View SCA components | READY | |
| View SCA vulnerabilities/issues | READY | |
| Generate/view SBOM | READY | Export from the project's SCA view; repo copies in `sbomb/` for comparison |
| Inspect component origins | READY | Signature project shows file-matched origins (SEED) |
| Inspect upgrade guidance | READY | requests 2.25.1, PyYAML 5.3.1, axios 0.21.0 |
| Inspect transitive-dependency guidance | READY | follow-redirects via axios; transitive deps of Flask and requests |
| Run binary scan / view results | BLOCKED | Tenant has no BINARY entitlement (PR #40). Job ready for when it does. Fallback: Black Duck Binary Analysis or Black Duck SCA |
| Run container scan / view results | BLOCKED | Tenant has no CONTAINER entitlement (PR #40). Fallback: Black Duck SCA container scan (`make demo-8`, passing on sca377) |
| DAST: web app, API, schedule, policy, daily/weekly/day/time, off-peak | BLOCKED | Polaris DAST scans from the cloud and needs a reachable target. The app only runs locally (PLAN decision 2b) and exposing it needs a decision (see "Decisions needed"). The scheduling clicks can be filmed on the Test Scheduling policy screen without a run |

## 3. Test management

| Use case | Status | Source / notes |
|---|---|---|
| View tests / inspect a test | SEED | Seven test types across the projects |
| Identify assessment/test type | SEED | SAST full, Rapid Static, SCA package, SCA signature |
| Identify branch associated with test | SEED | |
| View test status/results | READY | |
| Trigger analysis through supported workflow | READY | GitHub Actions (`make scan-polaris`) |
| Differentiate scheduled vs. workflow-triggered testing | BLOCKED | Needs a scheduled test, so an SCM-onboarded project (1) with a Test Scheduling policy, and one night of runs |

## 4. Issues / findings

| Use case | Status | Source / notes |
|---|---|---|
| View issues, open details, severity, description | READY | |
| View impacted versions | READY | SCA issues |
| View BDSA intelligence | READY | For example BDSA-2026-6870 (axios 0.21.0) in `mission-telemetry-utils` after seeding |
| View remediation guidance | READY | |
| Filter by application / project / branch | SEED | Needs the second application and branch |
| Filter by issue type, CWE, severity, tool type | READY | CWE-89, 78, 22, 502, 327, 611 in Python, more after the merge |
| Filter by reachability/exposure | VERIFY | Depends on the tenant's reachability feature for this language; check the filter exists |
| Filter by triage status | UI | Triage a few issues first (below) |
| Filter by fix-by status | UI | Needs the Issue policy with fix-by dates |
| Review, dismiss, close an issue; triage workflow | UI | Dismiss `weak_crypto.py` as "Mitigated" for the story; reset by reopening |
| Triage approval visibility/dashboard | VERIFY | Needs triage approval turned on for the organisation |

## 5. Policy management

| Use case | Status | Source / notes |
|---|---|---|
| Issue policy: create, name, rules, criteria, multiple rules, notify, build-break, fix-by, assign, save, edit | UI | "Demo: Critical and High risk" |
| Issue policy: violation and resulting action | READY once created | Existing Critical issues violate it; the action shows on the next scan of `main` (`make scan-polaris`) |
| PR policy: create, PR rule, assign | UI | "Demo: PR gate" |
| PR policy: trigger PR scan, violation, block PR | SEED | `make demo-17`. For a hard merge block, add the "Polaris policy gate" check as required on `main` while filming, then remove it |
| PR policy: update PR, re-run, subsequent result | SEED | `make demo-17-fix` |
| PR policy: merge and post-merge behaviour | VERIFY | Merging the fixed Stage 17 PR adds PyJWT 2.10.1 to `main`. Fine to keep, or revert after |
| Component policy: create, rule, action, assign (one or many), edit, delete | UI | "Demo: banned components" |
| Set organisation default Component policy | UI | Org-wide; see the warning above |
| Demonstrate component policy violation | READY once created | axios 0.21.0 / PyJWT 1.7.1 |
| Test Scheduling policy: create, scope, daily, weekly, day, time, assign | UI | Screens can be filmed |
| Demonstrate automatically started test | BLOCKED | As in 3 |

## 6. Policy assignment / inheritance / overrides

| Use case | Status | Source / notes |
|---|---|---|
| Assign at organisation / application / project / branch level | UI | Hierarchy exists after seeding |
| Inheritance org → application → project → branch | UI | Assign "Demo: Critical and High risk" at application level; show it on `demo/release-2.0` |
| Override inherited policies; identify overriding entities | UI | Override on project `nasa-dashboard-signature` |
| Reset inheritance at application / project / branch | UI | |
| Default policy template for new branches, new default / non-default branches | UI | Show it applying by pushing a new branch: `make demo-1` creates one |

## 7. Automated remediation / Fix PR

| Use case | Status | Source / notes |
|---|---|---|
| Create Fix PR for vulnerable direct dependency; dependency upgrade; recommended version; created branch and PR; issues resolved | VERIFY | `make demo-18` (CI-driven, PyPI). First live run not done. Backup: Black Duck SCA Fix PR, already exercised in August |
| Configure max PRs per branch | SEED | `make demo-18 MAX=1` |
| Configure short-term / long-term upgrade guidance | SEED | `make demo-18 GUIDANCE=LONG_TERM` |
| Fix PR from a component, bulk action, or via Component policy | VERIFY | Polaris UI Fix PR needs the GitHub SCM integration connected to `nasa-dashboard` |
| Static / AI Fix PR: eligible finding, AI fix, resulting PR | VERIFY | UI and entitlement; eligible findings: `sql_injection.py`, `command_injection.py`. Needs the SCM integration |
| Separate Static vs. SCA Fix PR configuration | VERIFY | `polaris_fixpr_filter_issueTypes` exists in the action; the showcase job is SCA only |

## 8. CI/CD and policy enforcement

All SEED via Stage 17: build-triggered scan, scan tied to the workflow, automatic policy evaluation, failing policy, failed workflow, remediation, re-run, re-evaluation, passing policy. Passing policy on its own: any green `polaris.yml` run. Needs the PR gate policy (5) created first.

## 9. Dashboards / visibility

| Use case | Status | Source / notes |
|---|---|---|
| Issue Summary, Executive Overview, application risk score | READY | |
| Portfolio risk, top vulnerable applications, filter by application | SEED | Needs the second application; better if the tenant has others |
| Test coverage by test type | SEED | |
| Risk trends, issue trends | READY | History since May 2026 |
| Policy adherence, Policy Management overview, org-level posture, drill-down to branch violations | UI | After the policies exist and one scan has run |

## 10. Reporting

All UI: open Reporting, latest reports, saved configurations, create custom report (type, scope, filters), generate, review, reuse. Save one configuration the night before so "saved configurations" and "reuse" have something to show.

## 11. Integrations

| Use case | Status | Source / notes |
|---|---|---|
| Create Jira issue from finding; issue-to-ticket relationship | VERIFY | Existing integration with `blackduck-polaris.atlassian.net` (SCRUM, shared with Jon Bettinger); click path unverified (Stage 4) |
| Automated ticket sync; scan-verified ticket closure | VERIFY | Ticket a Stage 17 PyJWT issue, then `make demo-17-fix` and merge to show closure after the rescan |
| Azure Boards workflow | BLOCKED | No Azure DevOps organisation |
| Black Duck SCA external analysis: configure, sync on demand, queued/imported tests, imported applications/projects/branches/issues | VERIFY | Connect Polaris to `sca377.poc.blackduck.com` (needs a Black Duck SCA API token for Polaris; register its name in `docs/NAMING.md` before creating it). Projects to import: `nasa-dashboard` (1.2.3, 2.0.0), `mission-telemetry-utils` 2.1.4, `nasa-dashboard-ci`. sca377 ends 2026-12-31 |

## 12. Black Duck Assist

All VERIFY (UI and entitlement): AI vulnerability summary (use CVE-2026-40175 / axios), AI code analysis and fix suggestion (`sql_injection.py`), natural-language questions about project statistics, test results, trends and configuration. The data is there; Assist itself is unchecked. `poc.polaris.blackduck.com` is the documented Assist demo tenant (`docs/ENVIRONMENTS.md`).

## 13. MCP / agentic developer workflow

| Use case | Status | Source / notes |
|---|---|---|
| Initialise Polaris-connected AI workflow; app/project context; available assessments | BLOCKED (setup) | Stage 16 is not built. Needs `@black-duck/mcp-server` (or the Claude plugin) configured with a Polaris token; only the SCA MCP is set up on this Mac. Mind UD-17215 (unclear error on a bad Polaris token) |
| Scan local code changes; review files scanned; findings; issue detail | BLOCKED (setup) | Same; Rapid Static via MCP. Good local change: copy `scenarios/stage-02/before-after/vulnerable.py.txt` into `src/vulnerable/` |
| Exclude dismissed issues; default-branch issues; move to remediation | BLOCKED (setup) | Dismiss one issue in the UI first (4) |

## Demo bundle map

| Video | Ready tomorrow? | Depends on |
|---|---|---|
| POL-01 Navigation and hierarchy | Yes after seed | `make polaris-seed`, labels |
| POL-02 SCM onboarding and sync | Partly | Single-repo onboarding only; no bulk, no Secure Tunnel |
| POL-03 SAST / Rapid Static | Yes after seed | Rapid Static passed on PR #40 |
| POL-04 SCA | Yes after seed | |
| POL-05 DAST | No | Hosted target decision |
| POL-06 Binary and container | No in Polaris | No BINARY/CONTAINER entitlement; film with Black Duck SCA (`make demo-8`) or get the entitlement |
| POL-07 Understanding and filtering findings | Yes | Fix-by filter needs the Issue policy |
| POL-08 Issue triage | Yes | Triage approval needs org setting |
| POL-09 Four policy types | Yes (UI) | Scheduling policy can be created, not proven by a run |
| POL-10 Assignment, inheritance, overrides | Yes (UI) | Org-level saves affect the whole organisation |
| POL-11 Policy enforcement in CI/CD | Yes after rehearsal | `make demo-17`, PR gate policy |
| POL-12 Test scheduling | No (screens only) | SCM-onboarded project plus a night of runs |
| POL-13 SCA Fix PR | Probably | First `make demo-18` run |
| POL-14 Static / AI Fix PR | Unknown | SCM integration and entitlement |
| POL-15 Dashboards | Yes after seed | |
| POL-16 Reporting | Yes (UI) | Save a configuration first |
| POL-17 Issue tracker workflows | Jira yes; Azure Boards no | |
| POL-18 External analysis / Black Duck SCA import | Unknown | Polaris-to-sca377 connection |
| POL-19 Black Duck Assist | Unknown | Entitlement |
| POL-20 MCP / agentic workflow | No | Polaris MCP setup (Stage 16) |

## Decisions needed

1. **Binary and container entitlements (POL-06).** Ask whoever administers the Polaris organisation whether BINARY and CONTAINER can be enabled; otherwise film POL-06 on Black Duck SCA.
2. **DAST target (POL-05).** Options: skip DAST tomorrow; use a Polaris DAST demo tenant/target owned by someone else (ask the owner); or expose our app through a tunnel or small cloud host with an IP allowlist (cost and risk; the app is deliberately vulnerable). CLAUDE.md allows DAST only against the demo app we host.
3. **Org-level policy clicks.** Is the Polaris organisation used by others? If yes, film org-level assignment and the default Component policy without saving.
4. **Required check for a hard merge block.** Adding "Polaris policy gate" as a required check on `main` is a repo setting; turn it on only while filming.
