#!/usr/bin/env bash
# Stage 1: commit and scan. Creates a demo/stage-1-<time> branch with one
# harmless commit, pushes it, and starts the Polaris and Black Duck SCA
# workflows on it. Results: Polaris project Application-Jessy-NASA-Dashboard / NASA-Dashboard, branch
# demo/stage-1-<time>; sca377 project nasa-dashboard-ci, version ci-branch.
# Usage: stage-01-commit-and-scan.sh [--dry-run] [--yes]
. "$(dirname "$0")/lib.sh"
require_gh; require_clean_tree

branch="${DEMO_PREFIX}stage-1-$(timestamp)"
start="$(git branch --show-current)"

say "Stage 1: commit and scan on $branch"
confirm "create and push branch $branch with one commit, then run polaris.yml and blackduck-sca.yml on it" || exit 0

trap 'git switch -q "$start" 2>/dev/null || true' EXIT
git fetch -q origin "$DEMO_BASE"
git switch -q -c "$branch" "origin/$DEMO_BASE"
mkdir -p scenarios/runs
echo "Stage 1 demo commit $(date -u +%FT%TZ)" > scenarios/runs/stage-1.txt
git add -f scenarios/runs/stage-1.txt   # runs/ is ignored on purpose; only demo branches carry it
git commit -q -m "demo: stage 1 commit and scan" 
git push -q -u origin "$branch"
git switch -q "$start"
trap - EXIT

gh workflow run polaris.yml --repo "$REPO" --ref "$branch"
gh workflow run blackduck-sca.yml --repo "$REPO" --ref "$branch"
sleep 5
say "Started. Watch:"
info "Polaris: $(latest_run_url polaris.yml "$branch")"
info "SCA:     $(latest_run_url blackduck-sca.yml "$branch")"
info "Polaris UI: Application-Jessy-NASA-Dashboard / NASA-Dashboard, branch $branch"
info "Black Duck SCA: project nasa-dashboard-ci, version ci-branch (shared by all non-main branches)"
info "Reset: make reset-1"
