#!/usr/bin/env bash
# Static Angular performance anti-pattern audit.
# Usage: ./scripts/audit-angular-performance.sh <path-to-src>
#
# Known limitations:
# - Line-based regex heuristic: ignores single-line //, /*, *, and <!-- comment
#   lines, but does not measure actual bundle sizes, Lighthouse CWV, or runtime
#   change-detection cycles.
# - Complement with ng build --stats-json, budgets in angular.json, and DevTools profiling.

set -euo pipefail

TARGET_DIR="${1:-src}"

if [[ ! -d "$TARGET_DIR" ]]; then
  echo "Error: Directory '$TARGET_DIR' does not exist." >&2
  exit 2
fi

ISSUES=0

strip_comments() {
  grep -Ev '^[^:]+:[0-9]+:[[:space:]]*(//|/\*|\*|<!--)' || true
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

echo "Auditing Angular performance patterns at: $TARGET_DIR"
echo "========================================="

# 1. Non-tree-shakeable heavy library imports (full lodash / moment)
heavy_imports=$({ grep -rnE "from[[:space:]]+['\"](lodash|moment)['\"]" "$TARGET_DIR" --include='*.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_comments)
report_matches "No full 'lodash' or 'moment' imports (use tree-shakeable alternatives)" "$heavy_imports"

# 2. Raw <img src=...> instead of NgOptimizedImage (ngSrc)
raw_img=$({ grep -rnE '<img\b[^>]*[[:space:]]src=' "$TARGET_DIR" --include='*.html' --include='*.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_comments)
report_matches "Prefer NgOptimizedImage (ngSrc) over raw <img src=...>" "$raw_img"

# 3. Expensive array methods (.filter/.sort/.reduce/.map) directly inside template interpolations
expensive_tpl=$({ grep -rnE '\{\{[^}]*\.(filter|sort|reduce|map)[[:space:]]*\(' "$TARGET_DIR" --include='*.html' --include='*.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_comments)
report_matches "No .filter()/.sort()/.reduce()/.map() directly inside template interpolations" "$expensive_tpl"

# 4. Eager component routing in *.routes.ts (prefer loadComponent/loadChildren)
eager_routes=$({ grep -rnE '^[[:space:]]*component:[[:space:]]*[A-Z][a-zA-Z0-9_]*Component\b' "$TARGET_DIR" --include='*.routes.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_comments)
report_matches "No eager component: references in *.routes.ts (use loadComponent/loadChildren)" "$eager_routes"

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "Performance audit finished with $ISSUES violation group(s)."
  exit 1
else
  echo "Performance audit passed with 0 violations."
  exit 0
fi
