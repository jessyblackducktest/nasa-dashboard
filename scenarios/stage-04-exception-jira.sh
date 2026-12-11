#!/usr/bin/env bash
# Stage 4: exception and Jira ticket. Guided stage: checks the fixtures exist
# and prints the talk track. It creates nothing in Polaris or Jira; the
# presenter does the clicks live, so there is nothing to reset here.
# Usage: stage-04-exception-jira.sh
. "$(dirname "$0")/lib.sh"
for f in docs/security-policy.md test-data/exception-example.md test-data/jira-ticket-example.md test-data/policy-violation.md; do
  [ -f "$REPO_ROOT/$f" ] || die "missing fixture $f"
done
say "Stage 4: exception and Jira (fixtures ok)"
info "1. Policy: docs/security-policy.md (Critical blocks release; exceptions need approver and expiry <= 90 days)."
info "2. Violation: test-data/policy-violation.md (urllib3 1.26.5, Critical)."
info "3. In Polaris (Application-Jessy-NASA-Dashboard / NASA-Dashboard, branch main): open the urllib3 issue and show the Jira ticket"
info "   the integration created (Jira site in docs/ENVIRONMENTS.md); expected shape: test-data/jira-ticket-example.md."
info "4. Exception: walk through test-data/exception-example.md (EXC-0001, requests 2.25.1 High, 30-day expiry)."
info "Reset: none; if you changed an issue's triage status live, set it back in Polaris."
