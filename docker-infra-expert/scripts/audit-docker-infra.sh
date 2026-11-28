#!/usr/bin/env bash
# Audit Dockerfiles and docker-compose files against production best practices.
# Usage: ./scripts/audit-docker-infra.sh <path-to-repo>
#
# Known limitations:
# - Line-based regex heuristic: ignores # comment lines, but does not execute
#   docker build, inspect multi-stage USER inheritance, or scan OS CVEs (use Trivy).
# - Does not replace docker build / docker compose config validation.

set -euo pipefail

TARGET_DIR="${1:-.}"

if [[ ! -d "$TARGET_DIR" ]]; then
  echo "Error: Directory '$TARGET_DIR' does not exist." >&2
  exit 2
fi

ISSUES=0

echo "Auditing Docker & infrastructure files in: $TARGET_DIR"
echo "========================================="

# Audit Dockerfiles
while IFS= read -r df; do
  [[ -z "$df" ]] && continue

  if grep -Ev '^[[:space:]]*#' "$df" | grep -qE '^FROM[[:space:]]+[^[:space:]]+:latest([[:space:]]|$)'; then
    echo "[FAIL] $df: uses unpinned ':latest' base image"
    ISSUES=$((ISSUES + 1))
  fi

  if ! grep -Ev '^[[:space:]]*#' "$df" | grep -qE '^USER[[:space:]]+'; then
    echo "[FAIL] $df: missing non-root 'USER' instruction"
    ISSUES=$((ISSUES + 1))
  elif grep -Ev '^[[:space:]]*#' "$df" | grep -qE '^USER[[:space:]]+(root|0)([[:space:]]|$)'; then
    echo "[FAIL] $df: runs as root user"
    ISSUES=$((ISSUES + 1))
  fi

  if ! grep -Ev '^[[:space:]]*#' "$df" | grep -qE '^HEALTHCHECK[[:space:]]+'; then
    echo "[FAIL] $df: missing 'HEALTHCHECK' instruction"
    ISSUES=$((ISSUES + 1))
  fi

  if grep -Ev '^[[:space:]]*#' "$df" | grep -qE '^(COPY|ADD)[[:space:]]+.*\.env(\b|[[:space:]])'; then
    echo "[FAIL] $df: copies .env file into container image"
    ISSUES=$((ISSUES + 1))
  fi

  if grep -Ev '^[[:space:]]*#' "$df" | grep -qE '^CMD[[:space:]]+\[.*"npm".*"start"'; then
    echo "[FAIL] $df: uses 'npm start' in CMD (use direct 'node dist/main.js' for SIGTERM handling)"
    ISSUES=$((ISSUES + 1))
  fi
done < <(find "$TARGET_DIR" -type f \( -name 'Dockerfile' -o -name 'Dockerfile.*' \) -not -path '*/node_modules/*' 2>/dev/null)

# Audit docker-compose files for :latest images
while IFS= read -r cf; do
  [[ -z "$cf" ]] && continue
  if grep -Ev '^[[:space:]]*#' "$cf" | grep -qE 'image:[[:space:]]*[^[:space:]]+:latest([[:space:]]|$)'; then
    echo "[FAIL] $cf: uses unpinned ':latest' image tag"
    ISSUES=$((ISSUES + 1))
  fi
done < <(find "$TARGET_DIR" -type f \( -name 'docker-compose*.yml' -o -name 'compose*.yml' \) -not -path '*/node_modules/*' 2>/dev/null)

echo "========================================="
if [[ "$ISSUES" -gt 0 ]]; then
  echo "Docker/Infra audit finished with $ISSUES violation(s)."
  exit 1
else
  echo "Docker/Infra audit passed with 0 violations."
  exit 0
fi
