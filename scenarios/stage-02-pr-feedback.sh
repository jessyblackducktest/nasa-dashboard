#!/usr/bin/env bash
# Stage 2: PR feedback. Opens a PR that adds one new intentional flaw (path
# traversal, CWE-22) so Polaris comments on the PR and the PR checks run.
# The flaw comes from scenarios/stage-02/before-after/; it only exists on the
# demo branch, never on main.
# Usage: stage-02-pr-feedback.sh [--dry-run] [--yes]
. "$(dirname "$0")/lib.sh"
require_gh; require_clean_tree

branch="${DEMO_PREFIX}stage-2-$(timestamp)"
start="$(git branch --show-current)"
src="scenarios/stage-02/before-after/vulnerable.py.txt"
dest="src/vulnerable/demo_pr_path_traversal.py"
[ -f "$REPO_ROOT/$src" ] || die "missing $src"

say "Stage 2: PR feedback on $branch"
confirm "create branch $branch adding $dest, push it and open a PR to main labelled demo" || exit 0

tmp="$(mktemp)"; cp "$REPO_ROOT/$src" "$tmp"   # read the template before switching branches
trap 'git switch -q "$start" 2>/dev/null || true; rm -f "$tmp"' EXIT
git fetch -q origin "$DEMO_BASE"
git switch -q -c "$branch" "origin/$DEMO_BASE"
cp "$tmp" "$dest"
git add "$dest"
git commit -q -m "feat: add thumbnail file lookup (demo stage 2)"
git push -q -u origin "$branch"
git switch -q "$start"
trap - EXIT

gh label create demo --repo "$REPO" --color BFD4F2 --description "Opened by a demo scenario script; closed by make reset" >/dev/null 2>&1 || true
url="$(gh pr create --repo "$REPO" --base main --head "$branch" --label demo \
  --title "Demo stage 2: add thumbnail file lookup" \
  --body "Opened by \`scenarios/stage-02-pr-feedback.sh\` for the Stage 2 demo (docs/SCENARIOS.md). Adds an intentional path traversal (CWE-22). Do not merge; \`make reset-2\` closes it.")"
say "PR opened: $url"
info "Expected: Polaris posts a PR comment flagging CWE-22 in $dest within ~5 minutes; all checks stay green (non-blocking)."
info "Fixed version for the 'after' half of the story: scenarios/stage-02/before-after/fixed.py.txt"
info "Reset: make reset-2"
