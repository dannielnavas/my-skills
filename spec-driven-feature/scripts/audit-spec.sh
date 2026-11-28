#!/usr/bin/env bash
# Validate that a feature specification markdown file contains all required sections.
# Usage: ./scripts/audit-spec.sh <path-to-spec.md>
#
# Known limitations:
# - Checks presence of markdown headings and Given/When/Then keywords only.
# - Cannot evaluate technical accuracy, completeness of edge cases, or business alignment.

set -euo pipefail

SPEC_FILE="${1:-}"

if [[ -z "$SPEC_FILE" || ! -f "$SPEC_FILE" ]]; then
  echo "Usage: $0 <path-to-spec.md>" >&2
  exit 2
fi

ISSUES=0

check_section() {
  local label="$1"
  local pattern="$2"

  if grep -qiE "$pattern" "$SPEC_FILE"; then
    echo "[PASS] Contains section: $label"
  else
    echo "[FAIL] Missing required section: $label"
    ISSUES=$((ISSUES + 1))
  fi
}

echo "Auditing feature spec: $SPEC_FILE"
echo "========================================="

check_section "Goal & Context" '^##[[:space:]]+.*(Goal|Context|Problem)'
check_section "Non-Goals / Out of Scope" '^##[[:space:]]+.*(Non-Goals|Out of Scope)'
check_section "Acceptance Criteria" '^##[[:space:]]+.*Acceptance Criteria'
check_section "API Contract" '^##[[:space:]]+.*API Contract'
check_section "Data Model & Migrations" '^##[[:space:]]+.*(Data Model|Migration)'
check_section "UI States" '^##[[:space:]]+.*UI States'
check_section "Edge Cases & Security" '^##[[:space:]]+.*(Edge Cases|Security)'
check_section "Vertical Slice Plan" '^##[[:space:]]+.*(Slice|Plan|Tasks)'

if grep -qiE 'Given .* when .* then' "$SPEC_FILE"; then
  echo "[PASS] Acceptance criteria use verifiable Given/When/Then format"
else
  echo "[FAIL] Acceptance criteria should include Given/When/Then statements"
  ISSUES=$((ISSUES + 1))
fi

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "Spec audit finished with $ISSUES missing item(s)."
  exit 1
else
  echo "Spec audit passed with 0 violations."
  exit 0
fi
