# Exception request (demo)

> Demo fixture for Stage 4. Fictional request; the IDs are placeholders.

| Field | Value |
|---|---|
| Exception ID | EXC-0001 |
| Application / project | NASA Dashboard / `nasa-dashboard` |
| Version | 1.2.3 (production) |
| Finding | `requests` 2.25.1, open High vulnerability (ID from the Polaris finding) |
| Policy | No Critical Vulnerabilities; Highs must be triaged before release (`docs/security-policy.md`) |
| Requested by | Dashboard team lead (demo persona) |
| Approver | AppSec manager (demo persona) |
| Decision | Approved, time-boxed |
| Expires | 30 days after approval |
| Tracking ticket | `test-data/jira-ticket-example.md` |

## Business justification
The upgrade lands with release 2.0.0. Upgrading the production line separately would force an unplanned full regression of the 1.2.x line.

## Compensating controls
- The app only makes outbound requests to fixed NASA and Open Notify hosts; no user-controlled URLs reach `requests`.
- Egress from the pod is limited to those hosts.
- The finding is re-reviewed when the exception expires.

## Exit criteria
Close the exception when 2.0.0 ships with the upgraded component and the rescan shows the finding resolved.
