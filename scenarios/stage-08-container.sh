#!/usr/bin/env bash
# Stage 8: container scan of the EOL base image (python:3.9-slim-buster) with
# Black Duck SCA container scanning. Runs container-scan.yml on a ref.
# Results: sca377 project nasa-dashboard-ci, version ci-container-main (main)
# or ci-container-branch (any other ref).
# Usage: stage-08-container.sh [ref] [--dry-run] [--yes]   (default ref: main)
. "$(dirname "$0")/lib.sh"
require_gh
ref="${1:-main}"; case "$ref" in --*) ref=main ;; esac
ver="ci-container-branch"; [ "$ref" = main ] && ver="ci-container-main"
say "Stage 8: container scan on $ref"
confirm "run container-scan.yml on $ref (writes nasa-dashboard-ci version $ver on sca377)" || exit 0
gh workflow run container-scan.yml --repo "$REPO" --ref "$ref"
sleep 5
info "Run: $(latest_run_url container-scan.yml "$ref")"
info "Expected (~4 min): Detect SUCCESS; sca377 project nasa-dashboard-ci, version $ver, OS packages from the EOL Debian buster base with their vulnerabilities."
info "Reset: none needed; re-running overwrites the same version."
