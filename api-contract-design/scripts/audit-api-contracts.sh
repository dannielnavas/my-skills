#!/usr/bin/env bash
# Audit NestJS controllers for API contract hygiene (Swagger tags, versioning, status codes).
# Usage: ./scripts/audit-api-contracts.sh <path-to-src>
#
# Known limitations:
# - Line-based regex heuristic: ignores single-line //, /*, and * comment lines,
#   but does not validate OpenAPI schema compatibility or breaking DTO changes.
# - Does not replace contract tests or openapi-typescript diff checks.

set -euo pipefail

TARGET_DIR="${1:-src}"

if [[ ! -d "$TARGET_DIR" ]]; then
  echo "Error: Directory '$TARGET_DIR' does not exist." >&2
  exit 2
fi

ISSUES=0
CONTROLLERS=0

echo "Auditing API contracts in: $TARGET_DIR"
echo "========================================="

while IFS= read -r ctrl; do
  [[ -z "$ctrl" ]] && continue
  CONTROLLERS=$((CONTROLLERS + 1))

  if ! grep -Ev '^[[:space:]]*(//|/\*|\*)' "$ctrl" | grep -qE '@ApiTags[[:space:]]*\('; then
    echo "[FAIL] $ctrl: missing @ApiTags() OpenAPI decorator"
    ISSUES=$((ISSUES + 1))
  fi

  if grep -Ev '^[[:space:]]*(//|/\*|\*)' "$ctrl" | grep -qE '@(Get|Post|Put|Patch|Delete)[[:space:]]*\(["'\''][^"'\'']*[A-Z]'; then
    echo "[FAIL] $ctrl: route path contains uppercase characters (use lowercase kebab-case)"
    ISSUES=$((ISSUES + 1))
  fi

  if grep -Ev '^[[:space:]]*(//|/\*|\*)' "$ctrl" | grep -qE 'success:[[:space:]]*false'; then
    echo "[FAIL] $ctrl: returns { success: false } instead of proper HTTP error status"
    ISSUES=$((ISSUES + 1))
  fi
done < <(find "$TARGET_DIR" -type f -name '*.controller.ts' ! -name '*.spec.ts' 2>/dev/null)

echo "Checked $CONTROLLERS controller(s)."
echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "API contract audit finished with $ISSUES violation(s)."
  exit 1
else
  echo "API contract audit passed with 0 violations."
  exit 0
fi
