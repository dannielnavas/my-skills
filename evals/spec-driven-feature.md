# Evals: `spec-driven-feature`

## Debe activarse (Positive)

1. **Prompt**: "Antes de programar, ayúdame a convertir esta historia de usuario de cancelación de órdenes en una spec técnica con contratos API y slices verticales."
   - **Resultado esperado**: Activa `spec-driven-feature` y produce Objetivo, Non-Goals, AC Given/When/Then, contrato API, estados UI y plan por slices.
2. **Prompt**: "Scope a new billing export epic across Angular and NestJS, documenting edge cases, migrations, and vertical PR slices."
   - **Resultado esperado**: Activa `spec-driven-feature` y valida la especificación con `audit-spec.sh`.

## NO debe activarse (Negative)

3. **Prompt**: "Arregla un typo en el texto del botón de guardar y ajusta su margen en SCSS."
   - **Resultado esperado**: NO activa `spec-driven-feature`; un bug mínimo de UI no requiere spec formal.
4. **Prompt**: "Actualiza la versión de Node en `.github/workflows/ci.yml` de 20 a 22."
   - **Resultado esperado**: NO activa `spec-driven-feature`; debe activar `github-actions-cicd`.
