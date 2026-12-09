#!/usr/bin/env bash
# Check that BLACKDUCKSCA_URL answers like a Black Duck SCA server before
# Detect runs. A down server (sca377 redirects to blackducksoftware.com when
# its app is stopped) otherwise makes Detect fail at boot with an unhelpful
# "Expected a JsonObject but was JsonPrimitive" error.
#
# Writes reachable=true|false to $GITHUB_OUTPUT (or prints it locally).
# Never prints the URL or the token.
set -u

out="${GITHUB_OUTPUT:-/dev/stdout}"
warn() { if [ -n "${GITHUB_ACTIONS:-}" ]; then echo "::warning title=Black Duck SCA preflight::$1"; else echo "WARNING: $1" >&2; fi; }

url="${BLACKDUCKSCA_URL:-}"
if [ -z "$url" ]; then
  warn "BLACKDUCKSCA_URL is not set, so the scan is skipped."
  echo "reachable=false" >> "$out"
  exit 0
fi
url="${url%/}"

case "$url" in
  */api*|*/ui*|*/login*)
    warn "BLACKDUCKSCA_URL seems to include a path. It must be the base URL only (docs/NAMING.md)." ;;
esac

body="$(mktemp)"
result="$(curl -sS -m 20 -o "$body" -w '%{http_code} %{content_type}' "$url/api/current-version" 2>/dev/null || echo "000 none")"
code="${result%% *}"
ctype="${result#* }"
rm -f "$body"

case "$code" in
  200)
    case "$ctype" in
      *json*) reachable=true ;;
      *) reachable=false; reason="HTTP 200 but not JSON ($ctype): not a Black Duck SCA API" ;;
    esac ;;
  401|403) reachable=true ;;  # the server is there; Detect will authenticate with the token
  000) reachable=false; reason="no response (DNS, network or TLS failure)" ;;
  3*) reachable=false; reason="HTTP $code redirect: the server is likely down or the URL is wrong" ;;
  *) reachable=false; reason="HTTP $code" ;;
esac

if [ "$reachable" = true ]; then
  echo "Black Duck SCA server answered (HTTP $code)."
else
  warn "Black Duck SCA server not reachable: ${reason}. Scan skipped. Check the instance is up and BLACKDUCKSCA_URL points at it."
  if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    echo "### Black Duck SCA scan skipped" >> "$GITHUB_STEP_SUMMARY"
    echo "The server behind \`BLACKDUCKSCA_URL\` did not answer like a Black Duck SCA API: ${reason}." >> "$GITHUB_STEP_SUMMARY"
  fi
fi
echo "reachable=$reachable" >> "$out"
