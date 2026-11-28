#!/usr/bin/env bash
# Static security audit for Angular + NestJS repositories (OWASP & secret hygiene).
# Usage: ./scripts/audit-security.sh <path-to-repo>
#
# Known limitations:
# - Line-based regex heuristic: ignores single-line //, /*, and * comments for
#   code checks (secrets are still scanned everywhere).
# - Does not detect runtime BOLA/IDOR, broken business logic, or vulnerable npm
#   dependencies; complement with npm audit, security tests, and manual review.

set -euo pipefail

TARGET_DIR="${1:-.}"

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

echo "Running OWASP security audit on: $TARGET_DIR"
echo "========================================="

# 1. Potential hardcoded secrets / private keys (scan even inside comments)
secrets=$(grep -rnE '(BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{36}|sk_live_[A-Za-z0-9]{20,})' "$TARGET_DIR" --exclude-dir=node_modules --exclude-dir=.git --exclude-dir=dist 2>/dev/null || true)
report_matches "No hardcoded private keys or cloud/API tokens" "$secrets"

# 2. Angular DomSanitizer bypasses
bypass=$({ grep -rnE 'bypassSecurityTrust(Html|Script|Url|ResourceUrl|Style)[[:space:]]*\(' "$TARGET_DIR" --include='*.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_comments)
report_matches "No unreviewed Angular DomSanitizer bypassSecurityTrust* calls" "$bypass"

# 3. eval() / new Function()
eval_usage=$({ grep -rnE '\b(eval[[:space:]]*\(|new Function[[:space:]]*\()' "$TARGET_DIR" --include='*.ts' --include='*.js' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_comments)
report_matches "No eval() or new Function() execution" "$eval_usage"

# 4. Unsafe raw SQL execution
raw_sql=$({ grep -rnE '[$](query|execute)RawUnsafe[[:space:]]*\(' "$TARGET_DIR" --include='*.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_comments)
report_matches "No unsafe raw SQL calls (\$queryRawUnsafe / \$executeRawUnsafe)" "$raw_sql"

# 5. Wildcard CORS with credentials
bad_cors=$({ grep -rnE "origin:[[:space:]]*(['\"]\*['\"]|true)" "$TARGET_DIR" --include='*.ts' --exclude-dir=node_modules --exclude-dir=dist 2>/dev/null || true; } | strip_comments)
report_matches "No wildcard CORS origin ('*' or true)" "$bad_cors"

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "Security audit finished with $ISSUES violation group(s)."
  exit 1
else
  echo "Security audit passed with 0 violations."
  exit 0
fi
