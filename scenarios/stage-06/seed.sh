# shellcheck shell=bash
# Stage 6 data and helpers. Sourced by stage-06-*.sh; needs lib.sh first.
STAGE6_CVE="CVE-2026-40175"
STAGE6_BDSA="BDSA-2026-6870"
# project|version|seeded status|justification   (docs/usecase3-demo-runbook.md)
STAGE6_VERSIONS=(
  "nasa-dashboard|1.2.3|REMEDIATION_REQUIRED|Legacy release line; upgrade axios per upgrade guidance"
  "nasa-dashboard|2.0.0|UNDER_INVESTIGATION|Current release; assessing exploitability"
  "mission-telemetry-utils|2.1.4|NOT_AFFECTED|Vulnerable code path not reachable"
)
STAGE6_BOM_ACCEPT="application/vnd.blackducksoftware.bill-of-materials-6+json"

# stage6_vuln_items <version-href>: one JSON object per vulnerable-BOM entry for
# the demo CVE or its BDSA (Black Duck lists either name, with the other related).
# Media type v6 has vulnerabilityName; v8 (2024.7+) drops it for vulnerabilityId
# (release notes, "API enhancements"), so match on either.
stage6_vuln_items() {
  sca_get "$1/vulnerable-bom-components?limit=1000" "$STAGE6_BOM_ACCEPT" \
    | jq -c --arg cve "$STAGE6_CVE" --arg bdsa "$STAGE6_BDSA" '
        .items[]? | select(
          ((.vulnerabilityWithRemediation.vulnerabilityName // .vulnerabilityWithRemediation.vulnerabilityId // "") as $id
            | $id == $cve or $id == $bdsa) or
          ((.vulnerabilityWithRemediation.relatedVulnerability // "") | endswith("/" + $cve)))'
}

# stage6_set_status <seed|reset>: sets every matching entry to the seeded
# status (seed) or back to NEW (reset). Lists all changes and confirms first.
stage6_set_status() {
  local mode="$1" plan="" row project version status why vhref item href cur want
  sca_auth
  for row in "${STAGE6_VERSIONS[@]}"; do
    IFS='|' read -r project version status why <<<"$row"
    vhref="$(sca_version_href "$project" "$version")"
    [ -n "$vhref" ] || { warn "$project $version not found; skipped"; continue; }
    while read -r item; do
      [ -n "$item" ] || continue
      href="$(jq -r '._meta.href' <<<"$item")"
      cur="$(jq -r '.vulnerabilityWithRemediation.remediationStatus' <<<"$item")"
      if [ "$mode" = seed ]; then want="$status"; else want="NEW"; why="Reset after demo (make reset-6)"; fi
      [ "$cur" = "$want" ] && { info "ok   $project $version already $want"; continue; }
      plan="${plan}${href}|${want}|${why}|${project} ${version}: ${cur} -> ${want}"$'\n'
    done < <(stage6_vuln_items "$vhref")
  done
  [ -n "$plan" ] || { say "Nothing to change."; return 0; }
  printf '%s' "$plan" | cut -d'|' -f4 | sed 's/^/      /'
  confirm "set the remediation statuses above on ${BLACKDUCKSCA_URL#https://}" || return 0
  printf '%s' "$plan" | while IFS='|' read -r href want why label; do
    body="$(jq -cn --arg s "$want" --arg c "$why" '{remediationStatus:$s, comment:$c}')"
    code="$(sca_put "$href" "$STAGE6_BOM_ACCEPT" "$body")"
    case "$code" in 2*) info "set  $label" ;; *) warn "HTTP $code for $label" ;; esac
  done
}
