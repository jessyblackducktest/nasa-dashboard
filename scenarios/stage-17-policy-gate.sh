#!/usr/bin/env bash
# Stage 17: policy enforcement in CI/CD. Opens a PR from demo/stage-17-* that
# adds a vulnerable direct dependency (PyJWT 1.7.1, CVE-2022-29217) so the
# Polaris Policy Gate workflow fails on the Polaris policy from
# docs/POLARIS-USECASES.md. Then `fix` pushes the upgrade to the same PR and
# the gate re-runs and passes.
# Usage: stage-17-policy-gate.sh [open|fix] [--dry-run] [--yes]
. "$(dirname "$0")/lib.sh"
require_gh

mode="${1:-open}"; case "$mode" in --*) mode=open ;; esac
BAD="PyJWT==1.7.1"
GOOD="PyJWT==2.10.1"

case "$mode" in
open)
  require_clean_tree
  branch="${DEMO_PREFIX}stage-17-$(timestamp)"
  start="$(git branch --show-current)"
  say "Stage 17: policy gate PR on $branch"
  confirm "create $branch adding $BAD to requirements.txt, push it and open a PR to main labelled demo" || exit 0
  trap 'git switch -q "$start" 2>/dev/null || true' EXIT
  git fetch -q origin "$DEMO_BASE"
  git switch -q -c "$branch" "origin/$DEMO_BASE"
  printf '\n# Stage 17 demo: token signing for the favourites API\n%s\n' "$BAD" >> requirements.txt
  git add requirements.txt
  git commit -q -m "feat: add JWT signing for favourites (demo stage 17)"
  git push -q -u origin "$branch"
  git switch -q "$start"; trap - EXIT
  gh label create demo --repo "$REPO" --color BFD4F2 --description "Opened by a demo scenario script; closed by make reset" >/dev/null 2>&1 || true
  url="$(gh pr create --repo "$REPO" --base main --head "$branch" --label demo \
    --title "Demo stage 17: add JWT signing for favourites" \
    --body "Opened by \`scenarios/stage-17-policy-gate.sh\` (docs/SCENARIOS.md Stage 17). Adds $BAD (CVE-2022-29217) so the Polaris policy gate fails. \`make demo-17-fix\` upgrades it; \`make reset-17\` closes this PR.")"
  say "PR opened: $url"
  info "Expected: 'Polaris policy gate' fails (policy violation) in ~5-8 minutes; the other checks stay green."
  info "Next: make demo-17-fix"
  ;;
fix)
  require_clean_tree
  branch="$(gh pr list --repo "$REPO" --state open --limit 50 --json headRefName \
            -q "[.[] | select(.headRefName | startswith(\"${DEMO_PREFIX}stage-17-\"))][0].headRefName")"
  [ -n "$branch" ] || die "No open Stage 17 PR. Run make demo-17 first."
  start="$(git branch --show-current)"
  say "Stage 17: remediate on $branch"
  confirm "on $branch replace $BAD with $GOOD in requirements.txt and push (the gate re-runs)" || exit 0
  trap 'git switch -q "$start" 2>/dev/null || true' EXIT
  git fetch -q origin "$branch"
  git switch -q -C "$branch" "origin/$branch"
  sed -i.bak "s/^${BAD}\$/${GOOD}/" requirements.txt && rm -f requirements.txt.bak
  grep -qx "$GOOD" requirements.txt || die "could not find $BAD in requirements.txt on $branch"
  git add requirements.txt
  git commit -q -m "fix: upgrade PyJWT to 2.10.1 (CVE-2022-29217, demo stage 17)"
  git push -q origin "$branch"
  git switch -q "$start"; trap - EXIT
  say "Pushed. Watch the gate re-run: $(latest_run_url polaris-policy-gate.yml "$branch")"
  info "Expected: 'Polaris policy gate' passes; Polaris shows the PyJWT issue resolved on the branch."
  ;;
*) die "usage: stage-17-policy-gate.sh [open|fix] [--dry-run] [--yes]" ;;
esac
