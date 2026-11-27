#!/usr/bin/env bash
# Audit GitHub Actions workflows for security and reliability best practices.
# Usage: ./scripts/audit-workflows.sh <path-to-.github/workflows>

set -euo pipefail

TARGET_DIR="${1:-.github/workflows}"

if [[ ! -d "$TARGET_DIR" ]]; then
  echo "Error: Directory '$TARGET_DIR' does not exist." >&2
  exit 2
fi

ISSUES=0
FILES_CHECKED=0
HAS_DEP_AUDIT=0

echo "Auditing GitHub Actions workflows in: $TARGET_DIR"
echo "========================================="

while IFS= read -r wf; do
  [[ -z "$wf" ]] && continue
  FILES_CHECKED=$((FILES_CHECKED + 1))

  if ! grep -qE '^permissions:' "$wf"; then
    echo "[FAIL] $wf: missing top-level 'permissions:' block"
    ISSUES=$((ISSUES + 1))
  fi

  if ! grep -qE 'timeout-minutes:' "$wf"; then
    echo "[FAIL] $wf: missing 'timeout-minutes:' on jobs"
    ISSUES=$((ISSUES + 1))
  fi

  if grep -qE '^[[:space:]]*run:.*\bnpm install\b' "$wf"; then
    echo "[FAIL] $wf: uses 'npm install' instead of deterministic 'npm ci'"
    ISSUES=$((ISSUES + 1))
  fi

  if grep -qE '\$\{\{[[:space:]]*github\.event\.(pull_request\.(title|body)|issue\.(title|body)|comment\.body|head_commit\.message)' "$wf"; then
    echo "[FAIL] $wf: potential script injection from untrusted github.event expression"
    ISSUES=$((ISSUES + 1))
  fi

  if grep -qE '\b(npm|pnpm|yarn)[[:space:]]+(npm[[:space:]]+)?audit\b' "$wf"; then
    HAS_DEP_AUDIT=1
  fi
done < <(find "$TARGET_DIR" -type f \( -name '*.yml' -o -name '*.yaml' \) 2>/dev/null)

if [[ "$FILES_CHECKED" -eq 0 ]]; then
  echo "[WARN] No workflow YAML files found in $TARGET_DIR"
else
  echo "Checked $FILES_CHECKED workflow file(s)."
  if [[ "$HAS_DEP_AUDIT" -eq 0 ]]; then
    echo "[FAIL] $TARGET_DIR: no workflow runs dependency vulnerability scanning (npm/pnpm/yarn audit)"
    ISSUES=$((ISSUES + 1))
  else
    echo "[PASS] Dependency vulnerability audit (npm/pnpm/yarn audit) configured in workflows"
  fi
fi

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "Workflow audit finished with $ISSUES violation(s)."
  exit 1
else
  echo "Workflow audit passed with 0 violations."
  exit 0
fi
