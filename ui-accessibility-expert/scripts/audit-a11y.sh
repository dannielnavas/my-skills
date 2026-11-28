#!/usr/bin/env bash
# Static WCAG accessibility audit for Angular HTML templates and SCSS stylesheets.
# Usage: ./scripts/audit-a11y.sh <path-to-src>
#
# Known limitations:
# - Line-based regex heuristic: ignores single-line //, /*, *, and <!-- comment
#   lines, but does not parse HTML ASTs, compute color contrast ratios, or test
#   keyboard focus traps/screen readers.
# - Complement with @angular-eslint/template accessibility rules and Playwright axe checks.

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

echo "Running WCAG accessibility audit on: $TARGET_DIR"
echo "========================================="

# 1. Clickable non-interactive elements (<div (click)> or <span (click)>)
clickable_divs=$({ grep -rnE '<(div|span)\b[^>]*\(click\)' "$TARGET_DIR" --include='*.html' --include='*.ts' 2>/dev/null || true; } | strip_comments)
report_matches "No clickable <div> or <span> elements (use <button> or <a>)" "$clickable_divs"

# 2. Images missing alt attribute
missing_alt=$({ grep -rnE '<img\b[^>]*>' "$TARGET_DIR" --include='*.html' 2>/dev/null || true; } | strip_comments | { grep -vE '\balt=' || true; })
report_matches "All <img> elements include an alt attribute" "$missing_alt"

# 3. Positive tabindex (breaks natural keyboard tab order)
pos_tabindex=$({ grep -rnE 'tabindex="[1-9][0-9]*"' "$TARGET_DIR" --include='*.html' --include='*.ts' 2>/dev/null || true; } | strip_comments)
report_matches "No positive tabindex values (use natural DOM order or 0/-1)" "$pos_tabindex"

# 4. outline: none / outline: 0 without focus-visible replacement
outline_none=$({ grep -rnE 'outline:[[:space:]]*(none|0)\b' "$TARGET_DIR" --include='*.scss' --include='*.css' 2>/dev/null || true; } | strip_comments)
report_matches "No blind outline: none/0 removing keyboard focus visibility" "$outline_none"

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "Accessibility audit finished with $ISSUES violation group(s)."
  exit 1
else
  echo "Accessibility audit passed with 0 violations."
  exit 0
fi
