# shellcheck shell=bash
# Shared helpers for the scenario scripts. Source it; don't run it.
# Rules: never print secret values; only touch branches under demo/;
# every write to GitHub or a Black Duck instance is listed first and confirmed
# (pass --yes to skip the prompt, --dry-run to only list).

set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
REPO="${DEMO_REPO:-jessyblackducktest/nasa-dashboard}"
DEMO_PREFIX="demo/"
# Branch the demo branches start from. Override to rehearse before a merge:
# DEMO_BASE=session-3-scenarios make demo-1
DEMO_BASE="${DEMO_BASE:-main}"

DRY_RUN=false
ASSUME_YES=false
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --yes|-y) ASSUME_YES=true ;;
  esac
done

say()  { printf '\033[1m==> %s\033[0m\n' "$*"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '\033[33mWARN\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[31mERROR\033[0m %s\n' "$*" >&2; exit 1; }

need() { command -v "$1" >/dev/null 2>&1 || die "$1 is required. $2"; }

# Load .env if present, without echoing anything.
load_env() {
  if [ -f "$REPO_ROOT/.env" ]; then
    set -a; # shellcheck disable=SC1091
    . "$REPO_ROOT/.env"; set +a
  fi
}

require_env() {
  local missing=""
  for v in "$@"; do [ -n "${!v:-}" ] || missing="$missing $v"; done
  [ -z "$missing" ] || die "Set${missing} (in .env or the shell; see .env.example and docs/NAMING.md)."
}

require_gh() {
  need gh "Install the GitHub CLI and run: gh auth login"
  gh auth status >/dev/null 2>&1 || die "gh is not signed in. Run: gh auth login"
}

require_clean_tree() {
  $DRY_RUN && return 0
  [ -z "$(git -C "$REPO_ROOT" status --porcelain)" ] || die "Commit or stash your changes first; the script switches branches."
}

# confirm "<what will happen>": lists the action and asks, unless --yes.
# Returns 1 on --dry-run so callers can skip the write.
confirm() {
  info "PLAN: $*"
  if $DRY_RUN; then info "(dry run: not done)"; return 1; fi
  $ASSUME_YES && return 0
  read -r -p "    Go ahead? [y/N] " ans
  [[ "$ans" =~ ^[Yy]$ ]] || { info "skipped"; return 1; }
}

timestamp() { date -u +%Y%m%d-%H%M%S; }

# Print the newest run URL for a workflow on a branch (after a dispatch or push).
latest_run_url() {
  local workflow="$1" branch="$2" url="" since
  # Only accept runs created from 30 s before this call, so an older run on the
  # same branch is never reported as the one just started.
  since="$(date -u -v-30S +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u -d '-30 sec' +%Y-%m-%dT%H:%M:%SZ)"
  for _ in 1 2 3 4 5 6; do
    url="$(gh run list --repo "$REPO" --workflow "$workflow" --branch "$branch" --limit 5 --json url,createdAt \
      -q "[.[] | select(.createdAt >= \"$since\")][0].url // empty" 2>/dev/null || true)"
    [ -n "$url" ] && break
    sleep 5
  done
  echo "${url:-<not started yet: check the Actions tab>}"
}

# --- Black Duck SCA REST helpers (sca377). Token never printed. -------------

SCA_BEARER=""
sca_auth() {
  load_env
  require_env BLACKDUCKSCA_URL BLACKDUCKSCA_TOKEN
  need curl ""; need jq "Install jq (brew install jq)."
  BLACKDUCKSCA_URL="${BLACKDUCKSCA_URL%/}"
  SCA_BEARER="$(curl -sS -m 30 -X POST \
      -H "Authorization: token ${BLACKDUCKSCA_TOKEN}" \
      -H "Accept: application/vnd.blackducksoftware.user-4+json" \
      "${BLACKDUCKSCA_URL}/api/tokens/authenticate" | jq -r '.bearerToken // empty')" \
    || true
  [ -n "$SCA_BEARER" ] || die "Could not authenticate to Black Duck SCA. Check BLACKDUCKSCA_URL (base URL only) and that BLACKDUCKSCA_TOKEN is current (docs/RUNBOOK.md)."
}

# sca_get <path-or-url> [accept]
sca_get() {
  local url="$1" accept="${2:-application/json}"
  case "$url" in http*) ;; *) url="${BLACKDUCKSCA_URL}${url}" ;; esac
  curl -sS -m 60 -H "Authorization: Bearer ${SCA_BEARER}" -H "Accept: ${accept}" "$url"
}

# sca_put <url> <content-type> <json>  -> prints the HTTP status code
sca_put() {
  curl -sS -m 60 -o /dev/null -w '%{http_code}' -X PUT \
    -H "Authorization: Bearer ${SCA_BEARER}" -H "Content-Type: $2" -d "$3" "$1"
}

# sca_version_href <project> <version>: prints the version URL or nothing.
sca_version_href() {
  local p="$1" v="$2" phref
  phref="$(sca_get "/api/projects?q=name:$(jq -rn --arg s "$p" '$s|@uri')&limit=100" \
            | jq -r --arg n "$p" '.items[]? | select(.name==$n) | ._meta.href' | head -1)"
  [ -n "$phref" ] || return 0
  sca_get "${phref}/versions?q=versionName:$(jq -rn --arg s "$v" '$s|@uri')&limit=100" \
    | jq -r --arg n "$v" '.items[]? | select(.versionName==$n) | ._meta.href' | head -1
}
