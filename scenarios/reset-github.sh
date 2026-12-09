#!/usr/bin/env bash
# Reset Stages 1 and 2: close open PRs whose head is demo/stage-<n>-* and
# delete those remote branches. Only touches branches the stage scripts made
# (demo/stage-*); other demo/ branches, such as demo/vulnops, are left alone.
# Usage: reset-github.sh [stage-1|stage-2|all] [--dry-run] [--yes]
. "$(dirname "$0")/lib.sh"
require_gh

filter="${1:-all}"; case "$filter" in --*) filter=all ;; esac
case "$filter" in all) pat="${DEMO_PREFIX}stage-" ;; stage-1|stage-2) pat="${DEMO_PREFIX}${filter}-" ;; *) die "unknown filter $filter" ;; esac

say "Reset GitHub demo state ($pat*)"
prs="$(gh pr list --repo "$REPO" --state open --limit 100 --json number,headRefName \
        -q ".[] | select(.headRefName | startswith(\"$pat\")) | \"\(.number) \(.headRefName)\"")"
branches="$(git ls-remote --heads origin "refs/heads/${pat}*" | sed 's|.*refs/heads/||')"

if [ -z "$prs$branches" ]; then info "nothing to reset"; exit 0; fi
[ -n "$prs" ] && { info "open PRs:"; echo "$prs" | sed 's/^/      #/'; }
[ -n "$branches" ] && { info "branches:"; echo "$branches" | sed 's/^/      /'; }

confirm "close the PRs above and delete the branches above on $REPO" || exit 0
echo "$prs" | while read -r n _; do [ -n "$n" ] && gh pr close "$n" --repo "$REPO" --comment "Closed by make reset (demo scenario)." >/dev/null && info "closed #$n"; done
echo "$branches" | while read -r b; do
  case "$b" in "${DEMO_PREFIX}stage-"*) git push -q origin --delete "$b" && info "deleted $b" ;; *) warn "refusing to delete $b" ;; esac
done
git fetch -q --prune origin
say "Done. Polaris branches and sca377 ci-demo/* versions are not deleted by this reset (docs/SCENARIOS.md, Known issues)."
