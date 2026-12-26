# Shared helpers for smoke tests. Read-only checks with the job's az login; results go to the run summary.
set -euo pipefail
FAILED=0
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/stdout}"
pass() { echo "| ✅ | $1 |" >> "$SUMMARY"; echo "PASS $1"; }
fail() { echo "| ❌ | $1 |" >> "$SUMMARY"; echo "::error::smoke: $1"; FAILED=1; }
check() { # check "<description>" <command...>: passes when the command succeeds
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then pass "$desc"; else fail "$desc"; fi
}
header() { printf '### smoke: %s\n| | check |\n|---|---|\n' "$1" >> "$SUMMARY"; }
finish() { exit "$FAILED"; }
