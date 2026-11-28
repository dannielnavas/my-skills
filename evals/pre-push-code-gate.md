# Evals: `pre-push-code-gate`

## Debe activarse (Positive)

1. **Prompt**: "Antes de hacer `git push`, valida el código que voy a subir, guarda los comentarios en `PRE_PUSH_REVIEW.md` y bloquea el push si queda algo por mejorar."
   - **Resultado esperado**: Activa `pre-push-code-gate`, ejecuta `audit-pre-push.sh`, genera `PRE_PUSH_REVIEW.md`, verifica `--check-report` y bloquea el push si hay hallazgos abiertos.
2. **Prompt**: "Set up a Git `pre-push` hook that reviews outgoing changes, writes findings to `PRE_PUSH_REVIEW.md`, and prevents pushing when unresolved comments remain."
   - **Resultado esperado**: Activa `pre-push-code-gate`, configura `.git/hooks/pre-push` con `audit-pre-push.sh` y añade `PRE_PUSH_REVIEW.md` a `.git/info/exclude` o `.gitignore`.

## NO debe activarse (Negative)

3. **Prompt**: "Redacta la descripción del Pull Request con notas de rollback y revisa los Conventional Commits de la rama."
   - **Resultado esperado**: NO activa `pre-push-code-gate`; debe activar `git-pr-craftsman`.
4. **Prompt**: "Migra este componente Angular de `BehaviorSubject` a `signal()` y `computed()`."
   - **Resultado esperado**: NO activa `pre-push-code-gate`; debe activar `angular-signals-expert`.
