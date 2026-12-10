#!/usr/bin/env bash
# Stage 6 optional seed: give the three versions different remediation statuses
# so prompt 2 shows a spread (docs/usecase3-demo-runbook.md). Writes to sca377.
# Usage: stage-06-seed.sh [--dry-run] [--yes]
. "$(dirname "$0")/lib.sh"
. "$(dirname "$0")/stage-06/seed.sh"
say "Stage 6 seed: remediation statuses for $STAGE6_CVE"
stage6_set_status seed
