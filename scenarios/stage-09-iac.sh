#!/usr/bin/env bash
# Stage 9: IaC scan of the Helm chart in k8s/ (intentional misconfigurations).
# Runs iac-scan.yml on a ref. Results: sca377 project nasa-dashboard,
# version ci-iac-<ref>.
# Usage: stage-09-iac.sh [ref] [--dry-run] [--yes]   (default ref: main)
. "$(dirname "$0")/lib.sh"
require_gh
ref="${1:-main}"; case "$ref" in --*) ref=main ;; esac
say "Stage 9: IaC scan on $ref"
confirm "run iac-scan.yml on $ref (writes version ci-iac-$ref on sca377)" || exit 0
gh workflow run iac-scan.yml --repo "$REPO" --ref "$ref"
sleep 5
info "Run: $(latest_run_url iac-scan.yml "$ref")"
info "Expected (~1 min): Detect SUCCESS; sca377 project nasa-dashboard, version ci-iac-$ref, misconfiguration findings for the Helm chart in k8s/."
info "Reset: none needed; re-running overwrites the same version."
