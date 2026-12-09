#!/usr/bin/env bash
# Stage 6: SBOM blast radius (Use Case 3). Read-only preflight: checks that the
# pre-seeded project versions on sca377 still exist and still contain
# CVE-2026-40175 (axios 0.21.0), then prints the prompts to run in Claude.
# Needs BLACKDUCKSCA_URL and BLACKDUCKSCA_TOKEN in .env or the shell.
# Usage: stage-06-sbom-blast-radius.sh
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/stage-06/seed.sh"

sca_auth
say "Stage 6 preflight on ${BLACKDUCKSCA_URL#https://}"
ok=true
for row in "${STAGE6_VERSIONS[@]}"; do
  IFS='|' read -r project version _status _why <<<"$row"
  vhref="$(sca_version_href "$project" "$version")"
  if [ -z "$vhref" ]; then warn "$project $version: missing (re-seed it; docs/usecase3-demo-runbook.md)"; ok=false; continue; fi
  hits="$(stage6_vuln_items "$vhref" | jq -s 'length')"
  status="$(stage6_vuln_items "$vhref" | jq -rs '[.[].vulnerabilityWithRemediation.remediationStatus] | unique | join(",")')"
  if [ "$hits" -gt 0 ]; then info "ok   $project $version: $STAGE6_CVE present ($hits entries), status ${status:-?}"
  else warn "$project $version: $STAGE6_CVE not found in the vulnerable BOM"; ok=false; fi
done
$ok || die "Stage 6 is not demo-ready. Fix the items above first."

say "Ready. Prompts (docs/usecase3-demo-runbook.md):"
info "1. Inspect the BOM for 'mission-telemetry-utils:2.1.4' and list all direct and transitive dependencies."
info "2. Find all project versions affected by $STAGE6_CVE and report their current remediation status."
info "3. (optional) Generate an SBOM for nasa-dashboard:1.2.3."
info "Optional status spread before recording: make seed-6. Reset after: make reset-6"
