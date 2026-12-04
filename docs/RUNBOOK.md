# Runbook

## Credential rotation checklist

Names only. Never write token values in this repo, issues, PRs, or chat. Verify every name against `docs/NAMING.md` and the pinned action's `action.yml` before wiring (docs from different teams disagree).

Last rotation: Dec 2026 (Jessy, before Dec 4). GitHub `POLARIS_ACCESS_TOKEN` confirmed updated by Jessy on Dec 4.

### Steps

1. **Create** the new token in the tool's own UI, named `demo-env-<tool>-<type>` (for example `demo-env-polaris-access-token`).
2. **Store** the value in Keeper (not OneNote, not the repo).
3. **Update** the consumers in the table below.
4. **Verify** with `make health` (once it exists) or by running the tool's GitHub Action via `workflow_dispatch`. A 401 means a stale token, not a wrong URL or YAML.
5. **Delete** the old token in the tool's UI.
6. **Record** the date here and remove any plaintext copy from OneNote.

### Consumers

| Token (tool UI name) | GitHub secret | Other consumers |
|---|---|---|
| `demo-env-polaris-access-token` | `POLARIS_ACCESS_TOKEN` (plus `POLARIS_SERVER_URL`) | Bridge CLI env var; Polaris MCP / Claude plugin config under `~/.blackduck/mcp` |
| `demo-env-codesight-token` | none | Code Sight settings in VS Code (not GitHub) |
| `demo-env-sca-api-token` | `BLACKDUCKSCA_TOKEN` (plus `BLACKDUCKSCA_URL`, base URL only) | Detect env var; Black Duck SCA MCP on `sca377.poc.blackduck.com` |
| `demo-env-coverity-passphrase` | to be confirmed in `docs/NAMING.md` | Coverity Connect user |
| `demo-env-srm-api-key` | to be confirmed in `docs/NAMING.md` | SRM instance |
| Signal LLM gateway key | to be confirmed in `docs/NAMING.md` | Bridge `--stage signal`; MCP (names differ across Confluence pages) |

### Notes

- Legacy Polaris tokens (`quackin-time-demo`, `nasa-dash`, `jessy-codesight`) keep their names until rotated; delete any that are unused.
- No GitHub secret should be named after a Polaris token (for example `quackin-time-demo`).
- Ask before rotating credentials other people depend on.
