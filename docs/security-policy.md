# NASA Dashboard security policy (demo)

> Demo fixture. This is the policy the SE demo enforces in Stage 3 (policy gate) and Stage 4 (exception and Jira). It is not a Black Duck corporate policy.

## Scope
Applies to every build of `nasa-dashboard` scanned by Polaris (SAST, SCA), Black Duck SCA, Coverity, container and IaC scanning, and dynamic testing against the hosted demo copy.

## Release gate
| Severity | Gate | Remediation window |
|---|---|---|
| Critical | **Blocks release.** The build reports the violation; the release cannot ship without a fix or an approved exception. | 7 days |
| High | Warns. Must be triaged before release. | 30 days |
| Medium | Tracked. | 90 days |
| Low | Tracked, best effort. | Next major release |

Policies in this repo are evaluated in CI with `mark_build_status: success`, so a violation is reported in Polaris and in the PR comment instead of failing the workflow. The "block" in the demo is shown in Polaris / SRM policy status, not as a red CI run.

## Open source rules
- No component with a known Critical vulnerability (example violation: `test-data/policy-violation.md`).
- No end-of-life base images in containers.
- Licenses must be on the approved list; copyleft licenses need legal review.

## Code rules
- No hardcoded secrets. Secrets come from environment variables or the secret store.
- No CWE Top 25 weakness may ship at Critical or High severity without an exception.

## Exceptions
An exception (risk acceptance) needs: the finding, the business reason, compensating controls, an approver from AppSec, and an expiry of no more than 90 days. Exceptions are recorded in the scanning tool and linked to a tracking ticket. Examples: exception `test-data/exception-example.md`; auto-created ticket `test-data/jira-ticket-example.md`.

## Ownership
- Application owner: NASA Dashboard team (demo persona).
- Policy owner: AppSec (demo persona).
