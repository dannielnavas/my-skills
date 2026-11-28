---
name: pre-push-code-gate
description: >-
  Validate outgoing code before git push, write a structured review comments
  file (PRE_PUSH_REVIEW.md), and block pushing whenever unresolved improvements
  or violations remain. Use before pushing commits to a remote repository,
  setting up Git pre-push hooks, or gating pushes on automated and agent code
  review reports. Do NOT use for writing feature specs (use spec-driven-feature),
  drafting PR descriptions or Conventional Commits (use git-pr-craftsman), or
  implementing framework-specific features.
---

# Pre-Push Code Gate

Validate outgoing changes before `git push`, record every finding in a structured review file (`PRE_PUSH_REVIEW.md`), and block the push whenever any improvement remains unresolved.

---

## Non-Negotiable Rules

1. **Block Push When Improvements Exist**: Never execute `git push` if `PRE_PUSH_REVIEW.md` has `Status: BLOCKED` or contains any unresolved item (`- [ ]`, `[blocker]`, `[improvement]`, `[action-required]`).
2. **Always Produce a Review File**: Every pre-push check writes or updates `PRE_PUSH_REVIEW.md` (or the configured `--report` path) with file locations, severity, and concrete remediation steps—or explicitly records `Status: PASS` with 0 open items.
3. **Never Commit or Push the Review File**: Keep `PRE_PUSH_REVIEW.md` untracked (listed in `.gitignore` or `.git/info/exclude`). The gate fails if the review file is staged or tracked by Git.
4. **Validate Real Outgoing Changes**: Inspect the real diff against the base or upstream branch (`git diff <base>...HEAD`), run the project's real lint, typecheck, and test commands when configured, and combine those results with the automated gate script.
5. **Re-Validate After Fixing**: After addressing reported comments, re-run the gate so `PRE_PUSH_REVIEW.md` is regenerated with `Status: PASS` before pushing.
6. **No Silent Hook Bypass**: Never run `git push --no-verify` unless the user explicitly authorizes it for an emergency.

---

## Workflow

### 1. Run the Automated Pre-Push Gate
- Validate the outgoing diff against the base branch and generate `PRE_PUSH_REVIEW.md`:
  ```bash
  ./scripts/audit-pre-push.sh --base main --report PRE_PUSH_REVIEW.md
  ```
- For a standalone directory scan (outside a diff range):
  ```bash
  ./scripts/audit-pre-push.sh ./src --report PRE_PUSH_REVIEW.md
  ```

### 2. Run Project Checks & Agent Code Review
- Inspect `package.json` (or equivalent build config) and run the project's lint, typecheck, and test scripts.
- Review the outgoing `git diff` for correctness, edge cases, security, error handling, and missing tests.
- Record any additional findings in `PRE_PUSH_REVIEW.md` using the schema in [review-report-format.md](./references/review-report-format.md).

### 3. Enforce the Push Gate
- Verify the review file before pushing:
  ```bash
  ./scripts/audit-pre-push.sh --check-report PRE_PUSH_REVIEW.md
  ```
- **Exit `1` (BLOCKED)**: Stop immediately. Do **not** run `git push`. Summarize the open items from `PRE_PUSH_REVIEW.md`, apply fixes, and re-run from Step 1.
- **Exit `0` (PASS)**: All improvements are resolved and the review file is not tracked; proceed with `git push`.

### 4. Optional: Enforce Automatically via Git Hook
- Wire the gate into `.git/hooks/pre-push` or Husky using [examples/pre-push.hook.sh](./examples/pre-push.hook.sh) and [references/git-hook-setup.md](./references/git-hook-setup.md).

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Check existing `.git/hooks/pre-push`, `.husky/`, `lefthook.yml`, `.gitignore`, and `package.json` scripts so the gate integrates with the repository's existing workflow.
- **Respect Installed Versions & Dependencies**: Reuse existing linters, test runners, and hook managers; do not install Husky or new devDependencies unless requested.
- **Stay Within Scope**: Only flag issues in outgoing changes (or files explicitly requested); avoid blocking a push on unrelated legacy code outside the diff.
- **Report Real Verification**: Report the exact commands executed (`audit-pre-push.sh`, lint, typecheck, tests) and their actual exit status; never claim `Status: PASS` without running the checks.

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| Review report schema & gate rules | [references/review-report-format.md](./references/review-report-format.md) |
| Git `pre-push` hook & `.gitignore` setup | [references/git-hook-setup.md](./references/git-hook-setup.md) |

## Examples & Scripts

- [examples/pre-push.hook.sh](./examples/pre-push.hook.sh) — Ready-to-use Git `pre-push` hook that runs the gate and blocks push on open findings
- [examples/PRE_PUSH_REVIEW.pass.md](./examples/PRE_PUSH_REVIEW.pass.md) — Clean passing review report example
- [scripts/audit-pre-push.sh](./scripts/audit-pre-push.sh) — Pre-push code validator, report generator, and report gate checker

---

Verified with: TODO (confirm local `git` version, base branch name, and existing hook manager in target project) (2026-11-27)
