#!/usr/bin/env bash
# Audit a NestJS source directory against nestjs-clean-architecture rules.
# Usage: ./scripts/audit-nestjs-rules.sh <path-to-src>
#
# Known limitations:
# - Line-based regex heuristic: ignores single-line //, /*, and * comment lines,
#   but does not parse TypeScript ASTs or detect N+1 queries at runtime.
# - Does not replace nest build, Vitest tests, or manual architecture review.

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

echo "Auditing NestJS codebase at: $TARGET_DIR"
echo "========================================="

# 1. Direct process.env usage outside config files
env_usage=$({ grep -rnE '\bprocess\.env\b' "$TARGET_DIR" --include='*.ts' --exclude='*.spec.ts' --exclude='*config*.ts' --exclude='main.ts' 2>/dev/null || true; } | strip_comments)
report_matches "No direct process.env access outside config/main.ts" "$env_usage"

# 2. Untyped @Body() any
untyped_body=$({ grep -rnE '@Body\([^)]*\)[[:space:]]+[a-zA-Z0-9_]+:[[:space:]]*any\b' "$TARGET_DIR" --include='*.controller.ts' 2>/dev/null || true; } | strip_comments)
report_matches "No untyped @Body(): any in controllers" "$untyped_body"

# 3. Direct ORM/DB access inside controllers
orm_in_controllers=$({ grep -rnE '\b(PrismaService|EntityManager|DataSource|InjectRepository|getRepository)\b' "$TARGET_DIR" --include='*.controller.ts' 2>/dev/null || true; } | strip_comments)
report_matches "No direct ORM/repository injection inside *.controller.ts" "$orm_in_controllers"

# 4. Circular dependency workaround forwardRef()
forward_ref=$({ grep -rnE '\bforwardRef\s*\(' "$TARGET_DIR" --include='*.ts' --exclude='*.spec.ts' 2>/dev/null || true; } | strip_comments)
report_matches "No forwardRef() circular dependency workarounds" "$forward_ref"

# 5. console.log in production NestJS code (use Nest Logger or Pino)
console_logs=$({ grep -rnE '\bconsole\.(log|warn|error|debug)\s*\(' "$TARGET_DIR" --include='*.ts' --exclude='*.spec.ts' 2>/dev/null || true; } | strip_comments)
report_matches "No console.log/error in production code (use structured Logger)" "$console_logs"

# 6. Global ValidationPipe check in main.ts (if present)
if [[ -f "$TARGET_DIR/main.ts" ]]; then
  if grep -qE 'useGlobalPipes' "$TARGET_DIR/main.ts" && grep -qE 'whitelist[[:space:]]*:[[:space:]]*true' "$TARGET_DIR/main.ts"; then
    echo "[PASS] main.ts enables global ValidationPipe with whitelist: true"
  else
    echo ""
    echo "[FAIL] main.ts must enable useGlobalPipes(new ValidationPipe({ whitelist: true, ... }))"
    ISSUES=$((ISSUES + 1))
  fi
fi

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "Audit finished with $ISSUES rule violation group(s)."
  exit 1
else
  echo "Audit passed with 0 violations."
  exit 0
fi
