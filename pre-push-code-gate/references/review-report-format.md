# Pre-Push Review Report Format (`PRE_PUSH_REVIEW.md`)

Every pre-push validation produces a Markdown report file (default: `PRE_PUSH_REVIEW.md`). Both humans and `scripts/audit-pre-push.sh --check-report` read this file to decide whether `git push` is allowed or blocked.

---

## Required Header

The report must declare an explicit status line:

- `Status: PASS` — Zero open improvements; push is allowed.
- `Status: BLOCKED` — One or more unresolved findings exist; push is blocked.

---

## Severity Tags

| Tag | Meaning | Blocks Push? |
| :--- | :--- | :--- |
| `[blocker]` | Bugs, merge conflict markers, hardcoded secrets, focused `.only` tests, failing build/tests, or tracked review file | **Yes** |
| `[improvement]` | Debug leftovers (`console.log`, `debugger`), `@ts-ignore`/`@ts-nocheck`, empty `catch` blocks, missing error handling or tests | **Yes** |
| `[action-required]` | Any custom review comment written by an agent or reviewer that must be resolved before pushing | **Yes** |

---

## Blocking Report Example

```markdown
# Pre-Push Code Review Report

- **Status:** BLOCKED
- **Target:** git diff main...HEAD
- **Generated:** 2026-11-27T21:00:00Z
- **Open Improvements:** 2

## Findings & Comments

- [ ] `[blocker]` **Hardcoded secrets or private keys**: Remove credentials from `src/config/api.ts:14` and load them from environment configuration.
- [ ] `[improvement]` **Debug leftovers (`console.log` / `debugger`)**: Remove debug statement at `src/orders/orders.service.ts:42`.

## Next Steps

1. Fix every unchecked item above.
2. Re-run `./scripts/audit-pre-push.sh` to regenerate this report with `Status: PASS`.
3. Do **not** commit or push `PRE_PUSH_REVIEW.md`.
```

---

## How `--check-report` Evaluates the File

`./scripts/audit-pre-push.sh --check-report PRE_PUSH_REVIEW.md` exits with code `1` (blocking push) if **any** of the following is true:

1. The report file does not exist or is empty.
2. The file contains `Status: BLOCKED` or `Status: FAIL` (with or without Markdown bold `**Status:**`).
3. The file does not contain `Status: PASS`.
4. The file contains any unchecked checklist item (`- [ ] ...`).
5. The file contains an unresolved `[blocker]`, `[improvement]`, `[action-required]`, or `[warning]` line that is not explicitly marked done (`- [x]`).
6. The report file itself is tracked or staged in Git.

It exits with code `0` (allowing push) only when `Status: PASS` is present, zero open items remain, and the report file is not tracked or staged in Git.
