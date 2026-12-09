#!/usr/bin/env bash
# Stage 1: commit and scan. Creates a demo/stage-1-<time> branch with one
# harmless commit, pushes it, and starts the Polaris and Black Duck SCA
# workflows on it. Results: Polaris project jessy-nasa-dashboard, branch
# demo/stage-1-<time>; sca377 project nasa-dashboard, version ci-demo/stage-1-<time>.
# Usage: stage-01-commit-and-scan.sh [--dry-run] [--yes]
. "$(dirname "$0")/lib.sh"
require_gh; require_clean_tree

branch="${DEMO_PREFIX}stage-1-$(timestamp)"
start="$(git branch --show-current)"

say "Stage 1: commit and scan on $branch"
confirm "create and push branch $branch with one commit, then run polaris.yml and blackduck-sca.yml on it" || exit 0

git fetch -q origin "$DEMO_BASE"
git switch -q -c "$branch" "origin/$DEMO_BASE"
mkdir -p scenarios/runs
echo "Stage 1 demo commit $(date -u +%FT%TZ)" > scenarios/runs/stage-1.txt
git add scenarios/runs/stage-1.txt
git commit -q -m "demo: stage 1 commit and scan" 
git push -q -u origin "$branch"
git switch -q "$start"

gh workflow run polaris.yml --repo "$REPO" --ref "$branch"
gh workflow run blackduck-sca.yml --repo "$REPO" --ref "$branch"
sleep 5
say "Started. Watch:"
info "Polaris: $(latest_run_url polaris.yml "$branch")"
info "SCA:     $(latest_run_url blackduck-sca.yml "$branch")"
info "Polaris UI: application/project jessy-nasa-dashboard, branch $branch"
info "Black Duck SCA: project nasa-dashboard, version ci-$branch"
info "Reset: make reset-1"
