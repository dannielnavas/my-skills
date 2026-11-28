#!/usr/bin/env bash
# Run all skill audit scripts against their good/ (expect exit 0) and bad/ (expect exit 1) fixtures.
# Usage: ./tests/run-audit-tests.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
FIXTURES_DIR="$REPO_ROOT/tests/fixtures"

PASSED=0
FAILED=0

assert_exit() {
  local label="$1"
  local expected="$2"
  shift 2

  local output=""
  local actual=0
  if output=$("$@" 2>&1); then
    actual=0
  else
    actual=$?
  fi

  if [[ "$actual" -eq "$expected" ]]; then
    echo "[PASS] $label (exit $actual)"
    PASSED=$((PASSED + 1))
  else
    echo "[FAIL] $label (expected exit $expected, got $actual)"
    printf '%s\n' "$output"
    FAILED=$((FAILED + 1))
  fi
}

run_dir_skill_test() {
  local skill="$1"
  local script_name="$2"
  local script_path="$REPO_ROOT/$skill/scripts/$script_name"

  assert_exit "$skill (good)" 0 "$script_path" "$FIXTURES_DIR/$skill/good"
  assert_exit "$skill (bad)" 1 "$script_path" "$FIXTURES_DIR/$skill/bad"
}

run_git_pr_test() {
  local mode="$1"
  local expected="$2"
  local commit_msg="$3"
  local tmp_repo
  tmp_repo="$(mktemp -d)"

  (
    cd "$tmp_repo"
    git init -q -b main
    git config user.email "test@example.com"
    git config user.name "Test Runner"
    printf 'export const base = 1;\n' > base.ts
    git add base.ts
    git commit -q -m "chore: initial commit"
    git checkout -q -b feat/test-fixture
    cp "$FIXTURES_DIR/git-pr-craftsman/$mode/feature.ts" ./feature.ts
    git add feature.ts
    git commit -q -m "$commit_msg"
    "$REPO_ROOT/git-pr-craftsman/scripts/audit-pr-readiness.sh" main
  ) >/dev/null 2>&1 && actual=0 || actual=$?

  rm -rf "${tmp_repo:?}"

  if [[ "$actual" -eq "$expected" ]]; then
    echo "[PASS] git-pr-craftsman ($mode) (exit $actual)"
    PASSED=$((PASSED + 1))
  else
    echo "[FAIL] git-pr-craftsman ($mode) (expected exit $expected, got $actual)"
    FAILED=$((FAILED + 1))
  fi
}

run_pre_push_gate_test() {
  local mode="$1"
  local expected="$2"
  local tmp_repo
  tmp_repo="$(mktemp -d)"
  local actual=0
  local report_actual=0

  (
    cd "$tmp_repo"
    git init -q -b main
    git config user.email "test@example.com"
    git config user.name "Test Runner"
    printf 'export const base = 1;\n' > base.ts
    git add base.ts
    git commit -q -m "chore: initial commit"
    git checkout -q -b feat/test-pre-push
    cp "$FIXTURES_DIR/pre-push-code-gate/$mode/feature.ts" ./feature.ts
    git add feature.ts
    git commit -q -m "feat(fixture): add feature"
    "$REPO_ROOT/pre-push-code-gate/scripts/audit-pre-push.sh" --base main --report "$tmp_repo/PRE_PUSH_REVIEW.md"
  ) >/dev/null 2>&1 && actual=0 || actual=$?

  (
    cd "$tmp_repo"
    "$REPO_ROOT/pre-push-code-gate/scripts/audit-pre-push.sh" --check-report "$tmp_repo/PRE_PUSH_REVIEW.md"
  ) >/dev/null 2>&1 && report_actual=0 || report_actual=$?

  rm -rf "${tmp_repo:?}"

  if [[ "$actual" -eq "$expected" && "$report_actual" -eq "$expected" ]]; then
    echo "[PASS] pre-push-code-gate ($mode) (gate=$actual, report=$report_actual)"
    PASSED=$((PASSED + 1))
  else
    echo "[FAIL] pre-push-code-gate ($mode) (expected $expected, got gate=$actual report=$report_actual)"
    FAILED=$((FAILED + 1))
  fi
}

echo "Running audit script fixture suite"
echo "========================================="

run_dir_skill_test "angular-signals-expert" "audit-angular-rules.sh"
run_dir_skill_test "angular-performance-expert" "audit-angular-performance.sh"
run_dir_skill_test "nestjs-clean-architecture" "audit-nestjs-rules.sh"
run_dir_skill_test "api-contract-design" "audit-api-contracts.sh"
run_dir_skill_test "clean-code-solid-kiss" "audit-clean-code.sh"
run_dir_skill_test "testing-vitest-e2e" "audit-test-quality.sh"
run_dir_skill_test "security-owasp-audit" "audit-security.sh"
run_dir_skill_test "ui-accessibility-expert" "audit-a11y.sh"
run_dir_skill_test "github-actions-cicd" "audit-workflows.sh"
run_dir_skill_test "docker-infra-expert" "audit-docker-infra.sh"

assert_exit "spec-driven-feature (good)" 0 \
  "$REPO_ROOT/spec-driven-feature/scripts/audit-spec.sh" \
  "$FIXTURES_DIR/spec-driven-feature/good/spec.md"
assert_exit "spec-driven-feature (bad)" 1 \
  "$REPO_ROOT/spec-driven-feature/scripts/audit-spec.sh" \
  "$FIXTURES_DIR/spec-driven-feature/bad/spec.md"

run_git_pr_test "good" 0 "feat(fixture): add clean feature"
run_git_pr_test "bad" 1 "wip bad commit"

run_pre_push_gate_test "good" 0
run_pre_push_gate_test "bad" 1

echo "========================================="
echo "Audit fixture tests: $PASSED passed, $FAILED failed."

if [[ "$FAILED" -gt 0 ]]; then
  exit 1
fi
