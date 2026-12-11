# Environments

The instances this demo environment may point at. Scans go only to the instances listed here. Never point a scan at a production or customer tenant. Ask before you create or delete anything in a shared instance.

Owner: Jessy owns every tenant, demo project and credential below for now (PLAN decision 4, Dec 4); revisit in Session 7. Credentials live in Keeper. This file holds URLs and ownership only; secret names are in `docs/NAMING.md`.

Status: skeleton from Session 0 (2026-12-04). Sources: `docs/PLAN.md` sections 2 and 2b (Confluence "Product Demo and Testing Environments", "Black Duck SE Demo Environment", "Demo Environments"; M365 notes). Re-verify URLs before each session; Confluence pages for these instances were last edited in 2025-07 and 2026-01.

| Tool | Instance | Use in this demo | Owner / shared? | Verified |
|---|---|---|---|---|
| Polaris (SAST, SCA, Assist) | `https://polaris.blackduck.com` (CI secret `POLARIS_SERVER_URL`) | CI scans from GitHub Actions; app `Application-Jessy-NASA-Dashboard`, project `NASA-Dashboard`. Since 2026-12-11 the CI secrets point at Jessy's filming org (portfolio `cc40f654…`; effectively hers, Tim occasionally logs in). The earlier CI org (portfolio `78c38705…`) keeps the 2026-12-10/11 seed | Jessy | Lesson from May 2026 (PLAN 2c) |
| Polaris (Assist demo) | `poc.polaris.blackduck.com` | Polaris Assist demos | Shared SE | Not yet |
| Polaris (C.Dev) | C.Dev (URL in Keeper/Confluence) | Release-asset demos; Signal scan not visible there (PLAN 2b) | Shared | Not yet |
| Black Duck SCA + MCP | `https://sca377.poc.blackduck.com` | Use Case 3 (SBOM blast radius); projects `nasa-dashboard` 1.2.3/2.0.0, `mission-telemetry-utils` 2.1.4 | POC instance | Local SCA MCP server is configured for it (2026-12-04); not health-checked |
| Coverity, Seeker, Black Duck Alert on the sca377 POC host | Same POC host as sca377 (`sdc-sal-apps377`), per the Instance Manager page Jessy shared on 2026-12-09 | Candidates for Sessions 4 and 6 instead of the shared `*.demo` instances | Jessy | Read from a screenshot only; confirm URLs |
| Black Duck SCA (demo) | `sca.demo.blackduck.com` | Candidate target for the CI Detect job (Session 2) | Shared SE demo | Not yet |
| Coverity Connect | `coverity.demo.blackduck.com` | Session 4 | Shared SE demo | Not yet |
| SRM | `srm.demo.blackduck.com` | Session 4, pane of glass | Shared SE demo | Not yet |
| Seeker | `seeker.demo.blackduck.com` | Session 6, needs hosted app | Shared SE demo | Not yet |
| Jira (Polaris ticketing) | `blackduck-polaris.atlassian.net`, project SCRUM | Jira integration beat | Shared with Jon Bettinger | Not yet |

## Hosted app target (for Seeker / DAST)

Decided 2026-12-04 (PLAN decision 2b). DAST and fuzzing run only against these copies of the app.

| Target | Status | How |
|---|---|---|
| Local k3d cluster | **Primary** (to build in Session 6) | Helm chart in `k8s/`, image from `Dockerfile` imported with `k3d image import`; `make cluster-up` / `make deploy` / `make cluster-down` |
| Local container | Quick runs | `docker run` of the `Dockerfile` image, or `make run` without a container |
| Managed cloud cluster (EKS/AKS/GKE) | **Backup, disabled** until a running cost is approved | Same chart, different kube context; IP-allowlisted ingress required |

Prerequisite: a container runtime (Docker Desktop, Colima, OrbStack or Rancher Desktop) plus `k3d`, `kubectl` and `helm`. As of Dec 4 only `helm` is installed on Jessy's Mac; `make health` reports the rest.
