#!/usr/bin/env bash
# Audit current branch readiness before opening a Pull Request.
# Usage: ./scripts/audit-pr-readiness.sh [base-branch]
#
# Known limitations:
# - Inspects git status, added diff lines (ignoring +// comment lines), and
#   commit headers against the local base branch.
# - Does not replace build, test suites, or human code review of logic and risk.

set -euo pipefail

BASE_BRANCH="${1:-main}"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Error: Not inside a git repository." >&2
  exit 2
fi

ISSUES=0

echo "Auditing PR readiness against base: $BASE_BRANCH"
echo "========================================="

# 1. Working tree cleanliness
if [[ -n "$(git status --porcelain)" ]]; then
  echo "[FAIL] Uncommitted changes detected in working tree"
  ISSUES=$((ISSUES + 1))
else
  echo "[PASS] Working tree is clean"
fi

# 2. Check diff against base branch if base exists
if git rev-parse --verify "$BASE_BRANCH" >/dev/null 2>&1; then
  diff_content=$(git diff "$BASE_BRANCH"...HEAD -- ':(exclude)*lock*' ':(exclude)*.lock' 2>/dev/null || true)

  # Check debug artifacts in added code lines (ignore added single-line comments)
  debug_hits=$(printf '%s\n' "$diff_content" | grep -E '^\+' | grep -Ev '^\+\+\+|^\+[[:space:]]*(//|/\*|\*|#)' | grep -E '(console\.log\(|debugger;|test\.only\(|it\.only\(|describe\.only\()' || true)
  if [[ -n "$debug_hits" ]]; then
    echo ""
    echo "[FAIL] Debug or focused test artifacts found in added lines:"
    echo "$debug_hits"
    ISSUES=$((ISSUES + 1))
  else
    echo "[PASS] No console.log, debugger, or .only found in added lines"
  fi

  # Check PR size (added + deleted lines excluding lockfiles)
  changed_lines=$(git diff --numstat "$BASE_BRANCH"...HEAD -- ':(exclude)*lock*' ':(exclude)*.lock' | awk '{sum += $1 + $2} END {print sum+0}')
  if [[ "$changed_lines" -gt 600 ]]; then
    echo "[WARN] Large diff ($changed_lines lines changed). Consider splitting into smaller vertical PRs."
  else
    echo "[PASS] Diff size is reviewable ($changed_lines lines changed)"
  fi

  # Check Conventional Commits on branch commits
  bad_commits=$(git log "$BASE_BRANCH"..HEAD --pretty=format:'%h %s' | grep -Ev '^[0-9a-f]+ (feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-z0-9._/-]+\))?!?: .+' || true)
  if [[ -n "$bad_commits" ]]; then
    echo ""
    echo "[FAIL] Non-conventional commit messages found:"
    echo "$bad_commits"
    ISSUES=$((ISSUES + 1))
  else
    echo "[PASS] All branch commits follow Conventional Commits"
  fi
else
  echo "[WARN] Base branch '$BASE_BRANCH' not found locally; skipped diff/commit range checks."
fi

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "PR readiness audit finished with $ISSUES issue(s)."
  exit 1
else
  echo "PR readiness audit passed with 0 issues."
  exit 0
fi
