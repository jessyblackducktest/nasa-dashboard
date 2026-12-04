# Environments

The instances this demo environment may point at. Scans go only to the instances listed here. Never point a scan at a production or customer tenant. Ask before you create or delete anything in a shared instance.

Credentials live in Keeper. This file holds URLs and ownership only; secret names are in `docs/NAMING.md`.

Status: skeleton from Session 0 (2026-12-04). Sources: `docs/PLAN.md` sections 2 and 2b (Confluence "Product Demo and Testing Environments", "Black Duck SE Demo Environment", "Demo Environments"; M365 notes). Re-verify URLs before each session; Confluence pages for these instances were last edited in 2025-07 and 2026-01.

| Tool | Instance | Use in this demo | Owner / shared? | Verified |
|---|---|---|---|---|
| Polaris (SAST, SCA, Assist) | `https://polaris.blackduck.com` (CI secret `POLARIS_SERVER_URL`) | CI scans from GitHub Actions; app/project `jessy-nasa-dashboard` | Open (decision 4) | Lesson from May 2026 (PLAN 2c) |
| Polaris (Assist demo) | `poc.polaris.blackduck.com` | Polaris Assist demos | Shared SE | Not yet |
| Polaris (C.Dev) | C.Dev (URL in Keeper/Confluence) | Release-asset demos; Signal scan not visible there (PLAN 2b) | Shared | Not yet |
| Black Duck SCA + MCP | `https://sca377.poc.blackduck.com` | Use Case 3 (SBOM blast radius); projects `nasa-dashboard` 1.2.3/2.0.0, `mission-telemetry-utils` 2.1.4 | POC instance | Local SCA MCP server is configured for it (2026-12-04); not health-checked |
| Black Duck SCA (demo) | `sca.demo.blackduck.com` | Candidate target for the CI Detect job (Session 2) | Shared SE demo | Not yet |
| Coverity Connect | `coverity.demo.blackduck.com` | Session 4 | Shared SE demo | Not yet |
| SRM | `srm.demo.blackduck.com` | Session 4, pane of glass | Shared SE demo | Not yet |
| Seeker | `seeker.demo.blackduck.com` | Session 6, needs hosted app | Shared SE demo | Not yet |
| Jira (Polaris ticketing) | `blackduck-polaris.atlassian.net`, project SCRUM | Jira integration beat | Shared with Jon Bettinger | Not yet |

## Hosted app target (for Seeker / DAST)

Decided 2026-12-04: run the app more than one way. Primary: k8s via the Helm chart in `k8s/`. Secondary: local container for quick runs. The exact cluster or host is still open (see `docs/PLAN.md` section 4). DAST and fuzzing run only against this hosted copy.
