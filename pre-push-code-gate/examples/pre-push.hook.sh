#!/usr/bin/env bash
# Example Git pre-push hook wired to pre-push-code-gate.
# Copy to .git/hooks/pre-push and chmod +x .git/hooks/pre-push.

set -euo pipefail

BASE_BRANCH="${PRE_PUSH_BASE:-main}"
REPORT_FILE="${PRE_PUSH_REPORT:-PRE_PUSH_REVIEW.md}"
GATE_SCRIPT="${PRE_PUSH_GATE_SCRIPT:-./pre-push-code-gate/scripts/audit-pre-push.sh}"

if [[ ! -x "$GATE_SCRIPT" ]]; then
  echo "[ERROR] Pre-push gate script not found or not executable: $GATE_SCRIPT" >&2
  echo "Set PRE_PUSH_GATE_SCRIPT to the path of audit-pre-push.sh." >&2
  exit 1
fi

# 1. If an existing agent/reviewer report already has open improvements, block immediately.
if [[ -f "$REPORT_FILE" ]]; then
  if ! "$GATE_SCRIPT" --check-report "$REPORT_FILE"; then
    echo "" >&2
    echo "Push blocked: unresolved comments exist in $REPORT_FILE." >&2
    echo "Fix all items and re-run the pre-push gate before pushing." >&2
    exit 1
  fi
fi

# 2. Run automated validation on outgoing commits and regenerate the report.
if ! "$GATE_SCRIPT" --base "$BASE_BRANCH" --report "$REPORT_FILE"; then
  echo "" >&2
  echo "Push blocked: review findings were written to $REPORT_FILE." >&2
  exit 1
fi

# 3. Verify the generated report passes the gate and is not tracked/staged.
"$GATE_SCRIPT" --check-report "$REPORT_FILE"
