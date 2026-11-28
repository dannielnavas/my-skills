# Setting Up the Git `pre-push` Hook

To enforce the review gate automatically on every `git push`, install the hook and exclude `PRE_PUSH_REVIEW.md` from version control.

---

## 1. Keep `PRE_PUSH_REVIEW.md` Out of Git

Add the report file to your local Git exclude file (no repository diff required):

```bash
echo "PRE_PUSH_REVIEW.md" >> .git/info/exclude
```

Or add it to the project's `.gitignore` if the whole team shares the workflow:

```gitignore
PRE_PUSH_REVIEW.md
```

---

## 2. Option A: Native Git Hook (`.git/hooks/pre-push`)

Copy `examples/pre-push.hook.sh` into `.git/hooks/pre-push` and make it executable:

```bash
cp path/to/pre-push-code-gate/examples/pre-push.hook.sh .git/hooks/pre-push
chmod +x .git/hooks/pre-push
```

Ensure `GATE_SCRIPT` inside `.git/hooks/pre-push` points to your installed `audit-pre-push.sh` (for example `~/.agents/skills/pre-push-code-gate/scripts/audit-pre-push.sh` or `.github/skills/pre-push-code-gate/scripts/audit-pre-push.sh`).

---

## 3. Option B: Husky (`.husky/pre-push`)

If the repository already uses Husky, invoke the gate script from `.husky/pre-push`:

```sh
#!/usr/bin/env sh
./.github/skills/pre-push-code-gate/scripts/audit-pre-push.sh --base main --report PRE_PUSH_REVIEW.md
./.github/skills/pre-push-code-gate/scripts/audit-pre-push.sh --check-report PRE_PUSH_REVIEW.md
```

---

## 4. What Happens on `git push`

1. The hook validates the outgoing diff and generates/checks `PRE_PUSH_REVIEW.md`.
2. If any improvement or blocker is found, the hook exits `1`, **Git aborts the push**, and `PRE_PUSH_REVIEW.md` remains locally with every actionable comment.
3. Once all items are fixed and the re-run reports `Status: PASS`, `git push` succeeds cleanly.
