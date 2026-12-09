# Release candidate: nasa-dashboard 2.0.0-rc1 (demo)

> Demo fixture for the risk comparison beat. Figures match `test-data/risk-comparison.md` and are illustrative, not live scan results.

| Field | Value |
|---|---|
| Version | 2.0.0-rc1 |
| Status | Candidate, **blocked** by policy |
| Policy status | Failing: "No Critical Vulnerabilities" (see `test-data/policy-violation.md`) |
| Risk score | 83 (production is 18) |
| Open vulnerabilities | Critical 4 · High 11 · Medium 17 |

## What changed since 1.2.3
- New endpoints: `/api/apod-download` (raw APOD JSON) and `/api/layout` (import a saved panel layout).
- PyYAML added back for layout import.

## Why it is blocked
- A Critical in an open source component (`urllib3`) violates the release gate in `docs/security-policy.md`.
- New code paths introduce command injection and unsafe deserialization (threat model T1, T2).

## Path to release
1. Upgrade the flagged components (Fix PR or Signal agentic fix, Stage 5); the tests in `tests/` must stay green.
2. Remediate T1 and T2 or file exceptions with an expiry.
3. Rescan; the policy must pass before promotion to production.
