#!/usr/bin/env bash
# Audit an Angular source directory against angular-signals-expert rules.
# Usage: ./scripts/audit-angular-rules.sh <path-to-src>
#
# Known limitations:
# - Line-based regex heuristic: ignores single-line //, /*, *, and <!-- comment
#   lines, but does not parse TypeScript/HTML ASTs. Patterns inside multi-line
#   block comments or string literals may still produce false positives.
# - Does not replace ng build, Vitest/unit tests, or angular-eslint rules.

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

echo "Auditing Angular codebase at: $TARGET_DIR"
echo "========================================="

# 1. Legacy decorators (@Input, @Output, @ViewChild, @ContentChild, @NgModule)
legacy_decorators=$({ grep -rnE '@(Input|Output|ViewChild|ViewChildren|ContentChild|ContentChildren|NgModule)\s*\(' "$TARGET_DIR" --include='*.ts' 2>/dev/null || true; } | strip_comments)
report_matches "No legacy decorators (@Input/@Output/@ViewChild/@NgModule)" "$legacy_decorators"

# 2. Legacy structural directives (*ngIf, *ngFor, *ngSwitch)
legacy_control_flow=$({ grep -rnE '\*ng(If|For|Switch)\b' "$TARGET_DIR" --include='*.ts' --include='*.html' 2>/dev/null || true; } | strip_comments)
report_matches "No legacy structural directives (*ngIf/*ngFor/*ngSwitch)" "$legacy_control_flow"

# 3. BehaviorSubject usage (prefer native Signal Stores)
behavior_subjects=$({ grep -rnE '\bBehaviorSubject\b' "$TARGET_DIR" --include='*.ts' --exclude='*.spec.ts' 2>/dev/null || true; } | strip_comments)
report_matches "No BehaviorSubject in production code (use signal())" "$behavior_subjects"

# 4. .subscribe() inside components
component_subscribes=$({ grep -rnE '\.subscribe\s*\(' "$TARGET_DIR" --include='*.component.ts' 2>/dev/null || true; } | strip_comments)
report_matches "No .subscribe() calls inside *.component.ts" "$component_subscribes"

# 5. Missing ChangeDetectionStrategy.OnPush in @Component files
missing_onpush=""
while IFS= read -r file; do
  [[ -z "$file" ]] && continue
  if grep -qE '^[[:space:]]*@Component\s*\(' "$file" && ! grep -qE 'ChangeDetectionStrategy\.OnPush' "$file"; then
    missing_onpush+="${file}: missing ChangeDetectionStrategy.OnPush"$'\n'
  fi
done < <(find "$TARGET_DIR" -type f -name '*.ts' ! -name '*.spec.ts' 2>/dev/null)
missing_onpush="${missing_onpush%$'\n'}"
report_matches "All @Component classes declare ChangeDetectionStrategy.OnPush" "$missing_onpush"

# 6. ::ng-deep usage in stylesheets
ng_deep=$({ grep -rnE '::ng-deep' "$TARGET_DIR" --include='*.scss' --include='*.css' 2>/dev/null || true; } | strip_comments)
report_matches "No ::ng-deep in stylesheets" "$ng_deep"

# 7. !important usage in stylesheets
important_usage=$({ grep -rnE '!important' "$TARGET_DIR" --include='*.scss' --include='*.css' 2>/dev/null || true; } | strip_comments)
report_matches "No !important in stylesheets" "$important_usage"

# 8. Double BEM element violations (.block__el1__el2 or &__el1__el2)
double_bem=$({ grep -rnE '(__[a-zA-Z0-9-]+){2,}' "$TARGET_DIR" --include='*.scss' --include='*.css' --include='*.html' 2>/dev/null || true; } | strip_comments)
report_matches "No double BEM elements (__a__b)" "$double_bem"

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "Audit finished with $ISSUES rule violation group(s)."
  exit 1
else
  echo "Audit passed with 0 violations."
  exit 0
fi
