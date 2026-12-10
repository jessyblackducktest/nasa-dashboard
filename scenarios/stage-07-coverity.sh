#!/usr/bin/env bash
# Stage 7: Coverity SAST via the Black Duck Security Scan action (Bridge CLI).
# Runs coverity.yml on main, which commits a full scan to Coverity Connect on
# the sca377 POC host: project nasa-dashboard, stream nasa-dashboard-main.
# Only main is offered: a dispatch from another ref would commit that branch's
# results into the main stream. PRs to main get a preview scan automatically.
# Usage: stage-07-coverity.sh [--dry-run] [--yes]
. "$(dirname "$0")/lib.sh"
require_gh
say "Stage 7: Coverity scan of main"
confirm "run coverity.yml on main (commits a snapshot to stream nasa-dashboard-main on coverity377)" || exit 0
gh workflow run coverity.yml --repo "$REPO" --ref main
sleep 5
info "Run: $(latest_run_url coverity.yml main)"
info "Expected: Coverity Connect, project nasa-dashboard, stream nasa-dashboard-main, new snapshot with SQL injection (src/vulnerable/sql_injection.py) and a hardcoded credential (src/secrets/hardcoded_secret.py), among others."
info "Reset: none needed; each run adds a snapshot and the issue list stays the same."
