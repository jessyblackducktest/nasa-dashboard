# Credential and variable naming map

One row per credential, with its name in every consumer. Different Black Duck teams' docs disagree on names (see `docs/PLAN.md` section 2c), so this file is the single source of truth. **Wire nothing new until its row is verified** against the pinned action's `action.yml` or current product docs, with the version and date filled in.

Names only. Never write values here.

Status: Session 2 (2026-12-09). Rows with a date in the Verified column were checked against the sources below; `?` means not yet known.

## Token naming convention

Every token, API key or passphrase created in a tool's UI for this demo environment is named:

```
demo-env-<tool>-<type>
```

- `<tool>`: one of `polaris`, `sca`, `coverity`, `srm`, `codesight`, `seeker`, `bdba`, `signal`, `alert`. Use `sca` for Black Duck SCA (not `blackduck` or `blackducksca`).
- `<type>`: the tool's own word for the credential: `access-token` (Polaris), `api-token` (SCA, Seeker, BDBA), `api-key` (SRM, Signal), `passphrase` (Coverity), `token` (Code Sight).
- Lower case, hyphens only, no dates, owners or hostnames. One token per tool per consumer set; when rotating, create the new one with the same name, then delete the old one (`docs/RUNBOOK.md`).
- Register the name in the table below **before** creating it. `make check-names` fails if the repo mentions a `demo-env-*` name that is not in the table, and CI runs it with the unit tests.
- GitHub secrets never follow this pattern: they keep the names the action expects (`POLARIS_ACCESS_TOKEN`, `BLACKDUCKSCA_TOKEN`, ...).

| Credential | Tool UI token name | GitHub secret | Action input (`black-duck-security-scan`) | Detect property / env var | Bridge CLI env var | MCP / IDE | Verified |
|---|---|---|---|---|---|---|---|
| Polaris URL | n/a | `POLARIS_SERVER_URL` (exists, last updated 2026-05-20) | `polaris_server_url` | n/a | `BRIDGE_POLARIS_SERVERURL` (unverified) | ? | Action input and secret: v2.12.0, 2026-12-09 |
| Polaris token | `demo-env-polaris-access-token` | `POLARIS_ACCESS_TOKEN` (exists, last updated 2026-07-16) | `polaris_access_token` | n/a | `BRIDGE_POLARIS_ACCESSTOKEN` (unverified) | `~/.blackduck/mcp` config | Action input and secret: v2.12.0, 2026-12-09 |
| Polaris user API token (read-only use) | `demo-env-polaris-api-token` | n/a (local only) | n/a | n/a | n/a | Local file `~/.config/demo-env/polaris.env` (`POLARIS_ACCESS_TOKEN`, `POLARIS_SERVER_URL`), outside the repo | Created 2026-12-11 in the shared SE org (not the CI org) under a non-conforming name Claude suggested; rename to this at the next rotation. Used for GET-only API discovery |
| Black Duck SCA URL | n/a | `BLACKDUCKSCA_URL` (exists, last updated 2026-07-24) | `blackducksca_url` | `blackduck.url` / `BLACKDUCK_URL` | ? | SCA MCP config | Action v2.12.0 and Detect docs, 2026-12-09 |
| Black Duck SCA token | `demo-env-sca-api-token` | `BLACKDUCKSCA_TOKEN` (exists, last updated 2026-07-24) | `blackducksca_token` | `blackduck.api.token` / `BLACKDUCK_API_TOKEN` | ? | SCA MCP config | Action v2.12.0 and Detect docs, 2026-12-09 |
| Coverity URL / user / passphrase | `demo-env-coverity-passphrase` | to add in Session 4 (`COVERITY_URL`, `COVERITY_USER`, `COVERITY_PASSPHRASE` proposed) | `coverity_url`, `coverity_user`, `coverity_passphrase` | n/a | ? | n/a | Action inputs: v2.12.0, 2026-12-09 |
| SRM URL / API key | `demo-env-srm-api-key` | to add in Session 4 (`SRM_URL`, `SRM_API_KEY` proposed) | `srm_url`, `srm_apikey` | n/a | ? | n/a | Action inputs: v2.12.0, 2026-12-09 |
| Code Sight token | `demo-env-codesight-token` | none | n/a | n/a | n/a | VS Code settings; `CODESIGHT_DESKTOP_TOKEN_SOURCE` | Not yet |
| Signal LLM gateway key | (issued via Signal Trial Process) | ? | ? | n/a | `BRIDGE_SIGNAL_LLM_KEY` | `BLACKDUCK_MCP_GATEWAY_KEY` vs `BLACKDUCK_MCP_LLM_KEY` (Confluence pages disagree) | Conflict, resolve in Session 5 |

**Resolved conflict (Black Duck SCA):** the names in the chat and OneNote (`BLACKDUCK_URL`, `BLACKDUCK_API_TOKEN`) are **Detect's** environment variables. The GitHub secrets stay `BLACKDUCKSCA_URL` / `BLACKDUCKSCA_TOKEN`, which feed the action inputs `blackducksca_url` / `blackducksca_token`; the action passes them on to Detect. Don't create GitHub secrets with the Detect names.

## CI project and versions on Black Duck SCA (decided 2026-12-09)

sca377's licence allows **10 versions per project**. CI scans therefore go to their own project, `nasa-dashboard-ci`, with fixed version names, and `nasa-dashboard` is kept for the pre-seeded demo data (Stage 6: 1.2.3, 2.0.0).

| Workflow | Version on `main` | Version on any other branch or PR |
|---|---|---|
| `blackduck-sca.yml` | `ci-main` | `ci-branch` |
| `container-scan.yml` | `ci-container-main` | `ci-container-branch` |
| `iac-scan.yml` | `ci-iac-main` | `ci-iac-branch` |

A newer scan of the same version replaces the older one, so `ci-branch` shows whichever non-main branch scanned last. Never name versions after branches.

Black Duck lets only one project claim a given SCM repository. `nasa-dashboard` holds `https://github.com/jessyblackducktest/nasa-dashboard`, so `blackduck-sca.yml` sets `DETECT_EXCLUDED_DETECTOR_TYPES=GIT` (property `detect.excluded.detector.types`). Without it the source scan fails with HTTP 412 "SCM repository must be unique across all BlackDuck projects". Tested on sca377 2026-12-09: the scan passed with it.
Sources: "Projects can be associated with a single SCM Repository" (https://docs.blackduck.com/r/blackduck/latest/black-duck-documentation/updating-project-settings.html); package-manager scans from Detect 8+ fill in the project's repository URL when SCM integration is on (Black Duck SCA 2024.1.0 release notes, https://docs.blackduck.com/r/blackduck/latest/black-duck-documentation/new-and-changed-features.html).

## Polaris applications and projects (added 2026-12-10)

| Application | Project | Written by | Branches |
|---|---|---|---|
| `Application-Jessy-NASA-Dashboard` | `NASA-Dashboard` (existing, SCM-onboarded; same code as this repo) | `polaris.yml` (SAST full + SCA package), `polaris-showcase.yml` rapid-sast and fix-pr, `polaris-policy-gate.yml` | `main` (default), `demo/release-2.0`, PR branches by their own name |
| `Application-Jessy-NASA-Dashboard` | `nasa-dashboard-signature` | `polaris-showcase.yml` signature | `main` |
| `Application-Jessy-NASA-Dashboard` | `nasa-dashboard-binary` | `polaris-showcase.yml` binary (entitled in the filming org) | `main` |
| `Application-Jessy-NASA-Dashboard` | `nasa-dashboard-container` | `polaris-showcase.yml` container (entitled in the filming org) | `main` |
| `Application-Jessy-NASA-Dashboard` | `nasa-dashboard-polyglot` | `polaris-showcase.yml` build-required (fails on purpose) | `main` |
| `jessy-mission-telemetry` | `mission-telemetry-utils` | `polaris-showcase.yml` companion-project (`package/`) | `main` |

PR scans before 2026-12-10 used `github.ref_name`, so Polaris holds branches named `<n>/merge` (for example `39/merge`). They are leftovers; delete them in Polaris if they clutter a demo.

## Scan settings used in CI (verified 2026-12-09)

| Setting | Value | Source |
|---|---|---|
| Action version | `blackduck-inc/black-duck-security-scan@v2.12.0` (latest, 2026-11-04). `@v2` currently points to the same commit. | GitHub releases, tag `v2` = `v2.12.0` |
| Detect accuracy | `detect.accuracy.required=NONE` (env `DETECT_ACCURACY_REQUIRED`). It takes a list of detector types and defaults to `ALL`; `NONE` gives "the best results available regardless of accuracy". `LOW` is **not** a valid value. | Detect docs, Detector search and accuracy |
| Container scan | `detect.tools=CONTAINER_SCAN`, `detect.container.scan.file.path=<image .tar>`. The SCA server needs Black Duck SCA Secure Container and Match as a Service licensed and enabled, version 2023.10.0 or later, a unique project version, and the scan run on its own. | Detect docs, Container Scan |
| Binary scan (BDBA via SCA) | `detect.tools=BINARY_SCAN` | Detect docs, Tools |
| IaC scan | `detect.tools=IAC_SCAN`, `detect.iac.scan.paths=<paths>`. Licence requirement and supported formats (Helm, Kubernetes YAML) **not confirmed** from the docs. | Detect docs, Tools and IaC Scan |
| Detect env var rule | Property name in upper case, `.` replaced by `_` (Linux) | Detect docs, Using environment variables |

Sources (Detect "latest" = 12.2.0, read 2026-12-09):
- https://github.com/blackduck-inc/black-duck-security-scan/blob/v2.12.0/action.yml
- https://docs.blackduck.com/r/detect/latest/black-duck-detect/tools.html
- https://docs.blackduck.com/r/detect/latest/black-duck-detect/container-scan.html
- https://docs.blackduck.com/r/detect/latest/black-duck-detect/iac-scan.html
- https://docs.blackduck.com/r/detect/latest/black-duck-detect/detector-search-and-accuracy.html
- https://docs.blackduck.com/r/detect/latest/black-duck-detect/blackduck-server.html
- https://docs.blackduck.com/r/detect/latest/black-duck-detect/using-environment-variables.html

Rules:
- A GitHub secret is never named after a tool token (for example, no secret called `quackin-time-demo`).
- Legacy Polaris tokens (`quackin-time-demo`, `nasa-dash`, `jessy-codesight`) keep their names until rotated (see `docs/RUNBOOK.md`).
- GitHub only shows when a secret was last updated. `docs/RUNBOOK.md` says `POLARIS_ACCESS_TOKEN` was updated on Dec 4, but GitHub shows 2026-07-16 for it. Polaris scans still pass, so the stored token works; check the rotation record.
