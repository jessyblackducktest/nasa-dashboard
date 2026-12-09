# Jira ticket (demo)

> Demo fixture for Stage 4, the shape of the ticket the Polaris-to-Jira integration creates (Jira site and project in `docs/ENVIRONMENTS.md`). Fictional; the key and links are placeholders.

**Key:** SCRUM-XXX
**Type:** Bug · **Priority:** High · **Labels:** `security`, `polaris`, `nasa-dashboard`
**Summary:** [Polaris] Vulnerable component urllib3 1.26.5 in NASA-Dashboard / main

## Description
Polaris found a vulnerable open source component in `Application-Jessy-NASA-Dashboard / NASA-Dashboard / main`.

| Field | Value |
|---|---|
| Component | `urllib3` 1.26.5 (from `requirements.txt`) |
| Severity | High |
| Vulnerability | ID and description from the linked Polaris issue |
| Fix | Upgrade to the version Polaris recommends |
| Polaris issue | link from the integration |

## Acceptance criteria
- [ ] Component upgraded, or exception EXC-0001 linked (`test-data/exception-example.md`)
- [ ] `make test` green after the change
- [ ] Rescan shows the finding resolved

## Activity
- Created automatically by the Polaris Jira integration.
- Linked to exception EXC-0001 (approved, time-boxed).
