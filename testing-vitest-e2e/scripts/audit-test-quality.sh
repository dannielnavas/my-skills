#!/usr/bin/env bash
# Audit Vitest, Playwright, and Cypress test suites for common anti-patterns.
# Usage: ./scripts/audit-test-quality.sh <path-to-tests>

set -euo pipefail

TARGET_DIR="${1:-.}"

if [[ ! -d "$TARGET_DIR" ]]; then
  echo "Error: Directory '$TARGET_DIR' does not exist." >&2
  exit 2
fi

ISSUES=0

report_matches() {
  local title="$1"
  local matches="$2"

  if [[ -n "$matches" ]]; then
    echo ""
    echo "[FAIL] $title"
    echo "$matches"
    ISSUES=$((ISSUES + 1))
  else
    echo "[PASS] $title"
  fi
}

echo "Auditing test files at: $TARGET_DIR"
echo "========================================="

# 1. Focused tests (.only / fit / fdescribe)
focused=$(grep -rnE '\b(describe|it|test|context)\.only\s*\(|\b(fit|fdescribe)\s*\(' "$TARGET_DIR" --include='*.spec.ts' --include='*.test.ts' --include='*.cy.ts' 2>/dev/null || true)
report_matches "No focused tests (.only / fit / fdescribe)" "$focused"

# 2. Hardcoded Playwright sleep (waitForTimeout)
pw_sleeps=$(grep -rnE 'waitForTimeout\s*\(' "$TARGET_DIR" --include='*.spec.ts' --include='*.test.ts' 2>/dev/null || true)
report_matches "No Playwright page.waitForTimeout() arbitrary sleeps" "$pw_sleeps"

# 3. Hardcoded Cypress numeric waits (cy.wait(1000))
cy_sleeps=$(grep -rnE 'cy\.wait\s*\([[:space:]]*[0-9]+[[:space:]]*\)' "$TARGET_DIR" --include='*.cy.ts' --include='*.spec.ts' 2>/dev/null || true)
report_matches "No Cypress numeric cy.wait(<ms>) arbitrary sleeps" "$cy_sleeps"

# 4. XPath selectors in E2E tests
xpath_usage=$(grep -rnE '(xpath=|\.xpath\s*\(|//\*\[)' "$TARGET_DIR" --include='*.spec.ts' --include='*.cy.ts' 2>/dev/null || true)
report_matches "No fragile XPath selectors in E2E tests" "$xpath_usage"

# 5. Skipped tests left without explanation
skipped=$(grep -rnE '\b(describe|it|test|context)\.skip\s*\(' "$TARGET_DIR" --include='*.spec.ts' --include='*.test.ts' --include='*.cy.ts' 2>/dev/null || true)
report_matches "No unexplained .skip() tests committed" "$skipped"

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "Test quality audit finished with $ISSUES rule violation group(s)."
  exit 1
else
  echo "Test quality audit passed with 0 violations."
  exit 0
fi
