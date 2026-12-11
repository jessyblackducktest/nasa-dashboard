#!/usr/bin/env bash
# Seed Polaris for the Polaris use-case videos (docs/POLARIS-USECASES.md):
#  1. dispatch the Polaris Showcase workflow (all scans) on main;
#  2. create or refresh the long-lived non-default branch demo/release-2.0
#     from main and scan it, so Polaris shows a default and a non-default
#     branch with parent main.
# Needs polaris-showcase.yml on main (GitHub only dispatches workflows that
# exist on the default branch). Run it the day before filming: the scans take
# 10-20 minutes. Usage: polaris-seed.sh [--dry-run] [--yes]
. "$(dirname "$0")/lib.sh"
require_gh

RELEASE="${DEMO_PREFIX}release-2.0"
gh workflow view polaris-showcase.yml --repo "$REPO" >/dev/null 2>&1 \
  || die "polaris-showcase.yml is not on the default branch yet; merge it first."

say "Polaris seed"
if confirm "dispatch 'Polaris Showcase' (scan=all) on main"; then
  gh workflow run polaris-showcase.yml --repo "$REPO" --ref main -f scan=all
  info "run: $(latest_run_url polaris-showcase.yml main)"
fi

if confirm "create $RELEASE from origin/main if missing (never force; an existing branch keeps its release-only commits for Demo 7), then run Polaris Security Scan and Rapid Static on it"; then
  git fetch -q origin main
  if git ls-remote --exit-code --heads origin "$RELEASE" >/dev/null 2>&1; then
    info "$RELEASE exists; scanning it as it is (it carries release-only findings for Demo 7)."
  else
    git push -q origin "origin/main:refs/heads/$RELEASE"
  fi
  gh workflow run polaris.yml --repo "$REPO" --ref "$RELEASE"
  gh workflow run polaris-showcase.yml --repo "$REPO" --ref "$RELEASE" -f scan=rapid-sast
  info "run: $(latest_run_url polaris.yml "$RELEASE")"
fi
say "Done. Check Polaris: applications Application-Jessy-NASA-Dashboard (NASA-Dashboard plus 4 nasa-dashboard-* projects, alongside its existing ones) and jessy-mission-telemetry (1); NASA-Dashboard should list main (default) and $RELEASE."
