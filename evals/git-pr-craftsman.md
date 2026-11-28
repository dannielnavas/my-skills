# Evals: `git-pr-craftsman`

## Debe activarse (Positive)

1. **Prompt**: "Revisa mi diff contra `main`, valida los Conventional Commits y redacta una descripción de PR con notas de rollback."
   - **Resultado esperado**: Activa `git-pr-craftsman`, ejecuta `audit-pr-readiness.sh` y estructura la plantilla de PR basada en riesgos.
2. **Prompt**: "Perform a risk-based code review on this pull request, separating `[blocker]` issues from `[nit]` suggestions."
   - **Resultado esperado**: Activa `git-pr-craftsman` y revisa contratos, seguridad, migraciones y tests con etiquetas `[blocker]`/`[nit]`.

## NO debe activarse (Negative)

3. **Prompt**: "Redacta la especificación técnica completa con criterios de aceptación y vertical slices para una nueva feature de reembolsos."
   - **Resultado esperado**: NO activa `git-pr-craftsman`; debe activar `spec-driven-feature`.
4. **Prompt**: "Optimiza las consultas N+1 del repositorio de órdenes en NestJS."
   - **Resultado esperado**: NO activa `git-pr-craftsman`; debe activar `nestjs-clean-architecture`.
