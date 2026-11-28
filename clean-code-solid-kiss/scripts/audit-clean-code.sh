#!/usr/bin/env bash
# Static clean-code maintainability audit for TypeScript source directories.
# Usage: ./scripts/audit-clean-code.sh <path-to-src>
#
# Known limitations:
# - Line-based regex heuristic: ignores single-line //, /*, and * comments for
#   code patterns (except @ts-ignore/@ts-nocheck which live in comments).
# - Does not compute cyclomatic complexity or AST-level coupling; complement
#   with ESLint complexity and @typescript-eslint/no-explicit-any rules.

set -euo pipefail

TARGET_DIR="${1:-src}"

if [[ ! -d "$TARGET_DIR" ]]; then
  echo "Error: Directory '$TARGET_DIR' does not exist." >&2
  exit 2
fi

ISSUES=0

strip_comments() {
  grep -Ev '^[^:]+:[0-9]+:[[:space:]]*(//|/\*|\*)' || true
}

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

echo "Running clean-code audit on: $TARGET_DIR"
echo "========================================="

# 1. Explicit 'any' escape hatches in production TypeScript
any_usage=$({ grep -rnE '(:[[:space:]]*any\b|\bas[[:space:]]+any\b|<any>)' "$TARGET_DIR" --include='*.ts' --exclude='*.spec.ts' --exclude='*.test.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_comments)
report_matches "No explicit 'any' type escape hatches in production code" "$any_usage"

# 2. TypeScript compiler suppressions (@ts-ignore / @ts-nocheck)
ts_ignore=$(grep -rnE '@ts-(ignore|nocheck)\b' "$TARGET_DIR" --include='*.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true)
report_matches "No @ts-ignore or @ts-nocheck suppressions" "$ts_ignore"

# 3. Empty catch blocks swallowing errors
empty_catch=$({ grep -rnE 'catch[[:space:]]*(\([^)]*\))?[[:space:]]*\{[[:space:]]*\}' "$TARGET_DIR" --include='*.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_comments)
report_matches "No empty catch {} blocks silently swallowing errors" "$empty_catch"

# 4. Deep relative import traversal (4+ levels up indicates boundary violation)
deep_imports=$({ grep -rnE "from[[:space:]]+['\"](\.\./){4,}" "$TARGET_DIR" --include='*.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_comments)
report_matches "No deep relative imports (../../../../)" "$deep_imports"

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "Clean-code audit finished with $ISSUES violation group(s)."
  exit 1
else
  echo "Clean-code audit passed with 0 violations."
  exit 0
fi
