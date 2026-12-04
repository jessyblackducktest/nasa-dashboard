# Credential and variable naming map

One row per credential, with its name in every consumer. Different Black Duck teams' docs disagree on names (see `docs/PLAN.md` section 2c), so this file is the single source of truth. **Wire nothing new until its row is verified** against the pinned action's `action.yml` or current product docs, with the version and date filled in.

Names only. Never write values here.

Status: skeleton from Session 0 (2026-12-04). Every name below was copied from PLAN.md, RUNBOOK.md or `.github/workflows/polaris.yml` and is **unverified** unless a date appears in the Verified column.

| Credential | Tool UI token name | GitHub secret / variable | Action input | Bridge CLI env var | Detect | MCP / IDE | Verified against (version, date) |
|---|---|---|---|---|---|---|---|
| Polaris URL | n/a | `POLARIS_SERVER_URL` (secret, in use) | `polaris_server_url` | `BRIDGE_POLARIS_SERVERURL` | n/a | ? | In use in `polaris.yml`; not checked against docs |
| Polaris token | `demo-env-polaris-access-token` | `POLARIS_ACCESS_TOKEN` (in use) | `polaris_access_token` | `BRIDGE_POLARIS_ACCESSTOKEN` | n/a | `~/.blackduck/mcp` config | In use; not checked against docs |
| Black Duck SCA URL | n/a | `BLACKDUCKSCA_URL` (repo) vs `BLACKDUCK_URL` (chat, OneNote) | `blackducksca_url` | ? | `BLACKDUCK_URL` / `blackduck.url` | SCA MCP config | Conflict, resolve in Session 2 |
| Black Duck SCA token | `demo-env-sca-api-token` | `BLACKDUCKSCA_TOKEN` (repo) vs `BLACKDUCK_API_TOKEN` (chat) | `blackducksca_token` | ? | `BLACKDUCK_API_TOKEN` / `blackduck.api.token` | SCA MCP config | Conflict, resolve in Session 2 |
| Coverity passphrase | `demo-env-coverity-passphrase` | `COVERITY_PASSPHRASE` (proposed) | ? | ? | n/a | n/a | Not yet (Session 4) |
| SRM API key | `demo-env-srm-api-key` | `SRM_API_KEY` (proposed) | ? | ? | n/a | n/a | Not yet (Session 4) |
| Code Sight token | `demo-env-codesight-token` | none | n/a | n/a | n/a | VS Code settings; `CODESIGHT_DESKTOP_TOKEN_SOURCE` | Not yet |
| Signal LLM gateway key | (issued via Signal Trial Process) | ? | ? | `BRIDGE_SIGNAL_LLM_KEY` | n/a | `BLACKDUCK_MCP_GATEWAY_KEY` vs `BLACKDUCK_MCP_LLM_KEY` (Confluence pages disagree) | Conflict, resolve in Session 5 |

`?` means not yet known. Action input names are the conventional `black-duck-security-scan` inputs and must be checked against the pinned `@v2` `action.yml` before use.

Rules:
- A GitHub secret is never named after a tool token (for example, no secret called `quackin-time-demo`).
- Legacy Polaris tokens (`quackin-time-demo`, `nasa-dash`, `jessy-codesight`) keep their names until rotated (see `docs/RUNBOOK.md`).
