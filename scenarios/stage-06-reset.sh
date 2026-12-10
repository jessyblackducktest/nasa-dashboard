#!/usr/bin/env bash
# Stage 6 reset: set CVE-2026-40175 back to NEW on the three demo versions.
# Writes to sca377. Usage: stage-06-reset.sh [--dry-run] [--yes]
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/stage-06/seed.sh"
say "Stage 6 reset: remediation statuses for $STAGE6_CVE back to NEW"
stage6_set_status reset
