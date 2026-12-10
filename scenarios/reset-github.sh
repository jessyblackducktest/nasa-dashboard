#!/usr/bin/env bash
# Reset Stages 1, 2 and 17: close open PRs whose head is demo/stage-<n>-* and
# delete those remote branches. Only touches branches the stage scripts made
# (demo/stage-*); other demo/ branches, such as demo/vulnops, are left alone.
# Usage: reset-github.sh [stage-1|stage-2|stage-17|all] [--dry-run] [--yes]
. "$(dirname "$0")/lib.sh"
require_gh

filter="${1:-all}"; case "$filter" in --*) filter=all ;; esac
case "$filter" in all) pat="${DEMO_PREFIX}stage-" ;; stage-1|stage-2|stage-17) pat="${DEMO_PREFIX}${filter}-" ;; *) die "unknown filter $filter" ;; esac

say "Reset GitHub demo state ($pat*)"
prs="$(gh pr list --repo "$REPO" --state open --limit 100 --json number,headRefName \
        -q ".[] | select(.headRefName | startswith(\"$pat\")) | \"\(.number) \(.headRefName)\"")"
branches="$(git ls-remote --heads origin "refs/heads/${pat}*" | sed 's|.*refs/heads/||')"

local_branches="$(git for-each-ref --format='%(refname:short)' "refs/heads/${pat}*")"
if [ -z "$prs$branches$local_branches" ]; then info "nothing to reset"; exit 0; fi
if [ -n "$prs" ]; then info "open PRs:"; echo "$prs" | sed 's/^/      #/'; fi
if [ -n "$branches" ]; then info "branches:"; echo "$branches" | sed 's/^/      /'; fi
if [ -n "$local_branches" ]; then info "local branches:"; echo "$local_branches" | sed 's/^/      /'; fi

confirm "close the PRs above and delete the branches above on $REPO" || exit 0
echo "$prs" | while read -r n _; do
  if [ -n "$n" ]; then gh pr close "$n" --repo "$REPO" --comment "Closed by make reset (demo scenario)." >/dev/null && info "closed #$n"; fi
done
echo "$branches" | while read -r b; do
  [ -n "$b" ] || continue
  case "$b" in "${DEMO_PREFIX}stage-"*) git push -q origin --delete "$b" && info "deleted $b" ;; *) warn "refusing to delete $b" ;; esac
done
git fetch -q --prune origin
# Local copies left by the stage scripts (never the current branch).
git for-each-ref --format='%(refname:short)' "refs/heads/${pat}*" | while read -r b; do
  if [ "$b" != "$(git branch --show-current)" ]; then git branch -q -D "$b" && info "deleted local $b"; fi
done
say "Done. Polaris branches are not deleted by this reset; sca377 CI versions are fixed and get overwritten (docs/SCENARIOS.md, Known issues)."
