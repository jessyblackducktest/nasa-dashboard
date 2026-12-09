#!/usr/bin/env bash
# Check that every demo-env-* token name in the repo follows the convention in
# docs/NAMING.md ("Token naming convention") and is registered in its table.
# Names only; this never touches token values.
set -u
cd "$(git rev-parse --show-toplevel)"

tools='polaris|sca|coverity|srm|codesight|seeker|bdba|signal|alert'
types='access-token|api-token|api-key|passphrase|token'
pattern="^demo-env-($tools)-($types)\$"

# Registered = names in backticks on table rows of docs/NAMING.md.
registered="$(grep '^|' docs/NAMING.md | grep -oE '`demo-env-[a-z0-9-]+`' | tr -d '`' | sort -u)"
# Used = every demo-env-* name in tracked files.
used="$(git grep -hoE 'demo-env-[a-z0-9]+(-[a-z0-9]+)+' -- . | sort -u)"

fail=0
for n in $registered; do
  if ! [[ "$n" =~ $pattern ]]; then
    echo "NAMING.md registers '$n', which does not match demo-env-<tool>-<type>"; fail=1
  fi
done
for n in $used; do
  if ! grep -qx "$n" <<<"$registered"; then
    echo "'$n' is used here but not registered in docs/NAMING.md:"
    git grep -n "$n" -- . | sed 's/^/    /'
    fail=1
  fi
done
[ "$fail" = 0 ] && echo "Token names OK ($(wc -w <<<"$registered" | tr -d ' ') registered)."
exit "$fail"
