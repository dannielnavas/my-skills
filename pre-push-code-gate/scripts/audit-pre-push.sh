#!/usr/bin/env bash
# Validate outgoing code before git push, write a review comments report,
# and block pushing (exit 1) whenever unresolved improvements remain.
#
# Usage:
#   ./scripts/audit-pre-push.sh <target-dir> [--report <file>]
#   ./scripts/audit-pre-push.sh --base <branch> [--report <file>]
#   ./scripts/audit-pre-push.sh --check-report <report.md>
#
# Exit codes:
#   0 - Validation passed / report has no open improvements (safe to push)
#   1 - Findings detected or report has unresolved improvements (push BLOCKED)
#   2 - Invalid usage or missing target
#
# Known limitations:
# - Performs fast static checks on outgoing diff lines or target files.
# - Does not replace project build, typecheck, test suites, or human/agent review.

set -euo pipefail

MODE="dir"
TARGET_DIR=""
BASE_BRANCH=""
REPORT_FILE="PRE_PUSH_REVIEW.md"
CHECK_REPORT_FILE=""

usage() {
  echo "Usage:" >&2
  echo "  $0 <target-dir> [--report <file>]" >&2
  echo "  $0 --base <branch> [--report <file>]" >&2
  echo "  $0 --check-report <report.md>" >&2
  exit 2
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --base)
      [[ $# -ge 2 ]] || usage
      MODE="git"
      BASE_BRANCH="$2"
      shift 2
      ;;
    --report)
      [[ $# -ge 2 ]] || usage
      REPORT_FILE="$2"
      shift 2
      ;;
    --check-report)
      [[ $# -ge 2 ]] || usage
      MODE="check-report"
      CHECK_REPORT_FILE="$2"
      shift 2
      ;;
    -h|--help)
      usage
      ;;
    -*)
      echo "Error: Unknown option '$1'" >&2
      usage
      ;;
    *)
      if [[ -z "$TARGET_DIR" ]]; then
        TARGET_DIR="$1"
        shift
      else
        echo "Error: Unexpected argument '$1'" >&2
        usage
      fi
      ;;
  esac
done

check_report_tracked_in_git() {
  local report_path="$1"
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    if git ls-files --error-unmatch "$report_path" >/dev/null 2>&1; then
      return 0
    fi
    local staged=""
    staged=$(git diff --cached --name-only -- "$report_path" 2>/dev/null || true)
    if [[ -n "$staged" ]]; then
      return 0
    fi
  fi
  return 1
}

if [[ "$MODE" == "check-report" ]]; then
  if [[ ! -f "$CHECK_REPORT_FILE" ]]; then
    echo "Error: Review report file not found: $CHECK_REPORT_FILE" >&2
    exit 2
  fi

  if [[ ! -s "$CHECK_REPORT_FILE" ]]; then
    echo "[FAIL] Review report is empty: $CHECK_REPORT_FILE"
    exit 1
  fi

  GATE_ISSUES=0
  echo "Checking pre-push review report: $CHECK_REPORT_FILE"
  echo "========================================="

  if check_report_tracked_in_git "$CHECK_REPORT_FILE"; then
    echo "[FAIL] Review report '$CHECK_REPORT_FILE' is tracked or staged in Git. Exclude it before pushing."
    GATE_ISSUES=$((GATE_ISSUES + 1))
  else
    echo "[PASS] Review report is not tracked or staged in Git"
  fi

  if grep -Eq '(^|[[:space:]])(\*\*)?Status:(\*\*)?[[:space:]]*(BLOCKED|FAIL)\b' "$CHECK_REPORT_FILE"; then
    echo "[FAIL] Report status is BLOCKED/FAIL"
    GATE_ISSUES=$((GATE_ISSUES + 1))
  elif ! grep -Eq '(^|[[:space:]])(\*\*)?Status:(\*\*)?[[:space:]]*PASS\b' "$CHECK_REPORT_FILE"; then
    echo "[FAIL] Report is missing explicit 'Status: PASS' declaration"
    GATE_ISSUES=$((GATE_ISSUES + 1))
  else
    echo "[PASS] Report status is PASS"
  fi

  unchecked=$(grep -nE '^[[:space:]]*-[[:space:]]*\[[[:space:]]\]' "$CHECK_REPORT_FILE" || true)
  if [[ -n "$unchecked" ]]; then
    echo "[FAIL] Unresolved checklist items found in $CHECK_REPORT_FILE:"
    printf '%s\n' "$unchecked"
    GATE_ISSUES=$((GATE_ISSUES + 1))
  else
    echo "[PASS] No unchecked improvement items"
  fi

  open_tags=$(grep -nE '\[(blocker|improvement|action-required|warning)\]' "$CHECK_REPORT_FILE" | grep -Ev '^[0-9]+:[[:space:]]*-[[:space:]]*\[[xX]\]' || true)
  if [[ -n "$open_tags" ]]; then
    echo "[FAIL] Open review tags ([blocker]/[improvement]/[action-required]/[warning]) found:"
    printf '%s\n' "$open_tags"
    GATE_ISSUES=$((GATE_ISSUES + 1))
  else
    echo "[PASS] No open review severity tags"
  fi

  echo "========================================="
  if [[ "$GATE_ISSUES" -gt 0 ]]; then
    echo "Push BLOCKED: $GATE_ISSUES gate check(s) failed for $CHECK_REPORT_FILE."
    exit 1
  else
    echo "Push ALLOWED: $CHECK_REPORT_FILE passed all gate checks."
    exit 0
  fi
fi

if [[ "$MODE" == "dir" ]]; then
  if [[ -z "$TARGET_DIR" ]]; then
    usage
  fi
  if [[ ! -d "$TARGET_DIR" ]]; then
    echo "Error: Target directory not found: $TARGET_DIR" >&2
    exit 2
  fi
fi

if [[ "$MODE" == "git" ]]; then
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "Error: --base mode must be run inside a Git repository." >&2
    exit 2
  fi
  if ! git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
    echo "Error: Base branch '$BASE_BRANCH' not found locally." >&2
    exit 2
  fi
fi

ISSUES=0
FINDINGS_MD=""

add_finding() {
  local severity="$1"
  local title="$2"
  local guidance="$3"
  local matches="$4"

  if [[ -n "$matches" ]]; then
    echo ""
    echo "[FAIL] $title"
    printf '%s\n' "$matches"
    ISSUES=$((ISSUES + 1))
    FINDINGS_MD="${FINDINGS_MD}- [ ] \`[${severity}]\` **${title}**: ${guidance}"$'\n'
    FINDINGS_MD="${FINDINGS_MD}  \`\`\`text"$'\n'
    FINDINGS_MD="${FINDINGS_MD}${matches}"$'\n'
    FINDINGS_MD="${FINDINGS_MD}  \`\`\`"$'\n'
  else
    echo "[PASS] $title"
  fi
}

strip_code_comments_dir() {
  grep -Ev '^[^:]+:[0-9]+:[[:space:]]*(//|/\*|\*)' || true
}

extract_added_diff_lines() {
  git diff "$BASE_BRANCH"...HEAD -- ':(exclude)*lock*' ':(exclude)*.lock' 2>/dev/null \
    | awk '
      /^\+\+\+ b\// { file = substr($0, 7); next }
      /^@@ / {
        if (match($0, /\+[0-9]+/)) {
          line = substr($0, RSTART + 1, RLENGTH - 1) + 0
        }
        next
      }
      /^\+/ && $0 !~ /^\+\+\+/ {
        printf "%s:%d:%s\n", file, line, substr($0, 2)
        line++
        next
      }
      /^ / { line++; next }
    ' || true
}

TARGET_LABEL=""
ADDED_LINES=""

if [[ "$MODE" == "git" ]]; then
  TARGET_LABEL="git diff ${BASE_BRANCH}...HEAD"
  ADDED_LINES=$(extract_added_diff_lines)
else
  TARGET_LABEL="$TARGET_DIR"
fi

echo "Running pre-push code gate on: $TARGET_LABEL"
echo "========================================="

# 1. Merge conflict markers
if [[ "$MODE" == "git" ]]; then
  conflicts=$(printf '%s\n' "$ADDED_LINES" | grep -E '^[^:]+:[0-9]+:(<<<<<<<|=======|>>>>>>>)' || true)
else
  conflicts=$(grep -rnE '^(<<<<<<<|=======|>>>>>>>)' "$TARGET_DIR" --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist 2>/dev/null || true)
fi
add_finding "blocker" "No merge conflict markers" "Resolve all Git conflict markers before pushing." "$conflicts"

# 2. Hardcoded secrets or private keys
SECRET_PATTERN='(BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|sk_live_[A-Za-z0-9]{20,})'
if [[ "$MODE" == "git" ]]; then
  secrets=$(printf '%s\n' "$ADDED_LINES" | grep -E "$SECRET_PATTERN" || true)
else
  secrets=$(grep -rnE "$SECRET_PATTERN" "$TARGET_DIR" --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist 2>/dev/null || true)
fi
add_finding "blocker" "No hardcoded secrets or private keys" "Remove secrets from source code and load them from secure environment configuration." "$secrets"

# 3. Debug leftovers (console.log / debugger)
DEBUG_PATTERN='(console\.log[[:space:]]*\(|debugger[[:space:]]*;)'
if [[ "$MODE" == "git" ]]; then
  debug_hits=$(printf '%s\n' "$ADDED_LINES" | strip_code_comments_dir | grep -E "$DEBUG_PATTERN" || true)
else
  debug_hits=$({ grep -rnE "$DEBUG_PATTERN" "$TARGET_DIR" --include='*.ts' --include='*.js' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_code_comments_dir)
fi
add_finding "improvement" "No debug leftovers (console.log / debugger)" "Remove temporary debug statements or replace with a structured logger." "$debug_hits"

# 4. Focused tests (.only / fit / fdescribe)
FOCUSED_PATTERN='\b(test\.only|it\.only|describe\.only|fit|fdescribe)[[:space:]]*\('
if [[ "$MODE" == "git" ]]; then
  focused_hits=$(printf '%s\n' "$ADDED_LINES" | strip_code_comments_dir | grep -E "$FOCUSED_PATTERN" || true)
else
  focused_hits=$({ grep -rnE "$FOCUSED_PATTERN" "$TARGET_DIR" --include='*.ts' --include='*.js' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_code_comments_dir)
fi
add_finding "blocker" "No focused tests (.only / fit / fdescribe)" "Remove focused test modifiers so the full test suite executes." "$focused_hits"

# 5. TypeScript suppression directives (@ts-ignore / @ts-nocheck)
TS_SUPPRESS_PATTERN='@ts-(ignore|nocheck)\b'
if [[ "$MODE" == "git" ]]; then
  ts_suppress=$(printf '%s\n' "$ADDED_LINES" | grep -E "$TS_SUPPRESS_PATTERN" || true)
else
  ts_suppress=$(grep -rnE "$TS_SUPPRESS_PATTERN" "$TARGET_DIR" --include='*.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true)
fi
add_finding "improvement" "No @ts-ignore or @ts-nocheck suppressions" "Fix the underlying type mismatch instead of suppressing the TypeScript compiler." "$ts_suppress"

# 6. Empty catch blocks
EMPTY_CATCH_PATTERN='catch[[:space:]]*(\([^)]*\))?[[:space:]]*\{[[:space:]]*\}'
if [[ "$MODE" == "git" ]]; then
  empty_catch=$(printf '%s\n' "$ADDED_LINES" | strip_code_comments_dir | grep -E "$EMPTY_CATCH_PATTERN" || true)
else
  empty_catch=$({ grep -rnE "$EMPTY_CATCH_PATTERN" "$TARGET_DIR" --include='*.ts' --include='*.js' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_code_comments_dir)
fi
add_finding "improvement" "No empty catch blocks" "Handle, log, or rethrow errors explicitly instead of swallowing them." "$empty_catch"

# 7. Ensure report file itself is not tracked or staged in Git (git mode)
if [[ "$MODE" == "git" ]]; then
  if check_report_tracked_in_git "$REPORT_FILE"; then
    add_finding "blocker" "Review report file is not tracked or staged in Git" "Untrack '$REPORT_FILE' and add it to .gitignore or .git/info/exclude." "$REPORT_FILE"
  else
    echo "[PASS] Review report file is not tracked or staged in Git"
  fi
fi

REPORT_DIR=$(dirname "$REPORT_FILE")
mkdir -p "$REPORT_DIR"
GENERATED_AT=$(date -u '+%Y-%m-%dT%H:%M:%SZ')

if [[ "$ISSUES" -gt 0 ]]; then
  {
    echo "# Pre-Push Code Review Report"
    echo ""
    echo "- **Status:** BLOCKED"
    echo "- **Target:** $TARGET_LABEL"
    echo "- **Generated:** $GENERATED_AT"
    echo "- **Open Improvements:** $ISSUES"
    echo ""
    echo "## Findings & Comments"
    echo ""
    printf '%s' "$FINDINGS_MD"
    echo ""
    echo "## Next Steps"
    echo ""
    echo "1. Fix every unchecked item above."
    echo "2. Re-run the pre-push gate to regenerate this report with \`Status: PASS\`."
    echo "3. Do **not** push while this file contains open improvements, and do **not** commit this report file."
  } > "$REPORT_FILE"
else
  {
    echo "# Pre-Push Code Review Report"
    echo ""
    echo "- **Status:** PASS"
    echo "- **Target:** $TARGET_LABEL"
    echo "- **Generated:** $GENERATED_AT"
    echo "- **Open Improvements:** 0"
    echo ""
    echo "## Summary"
    echo ""
    echo "All automated pre-push checks passed with 0 unresolved improvements."
    echo ""
    echo "Safe to proceed with \`git push\`."
  } > "$REPORT_FILE"
fi

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "Push BLOCKED: $ISSUES improvement group(s) recorded in $REPORT_FILE."
  exit 1
else
  echo "Push ALLOWED: 0 improvements found. Report saved to $REPORT_FILE."
  exit 0
fi
