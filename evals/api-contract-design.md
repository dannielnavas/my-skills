# Evals: `api-contract-design`

## Debe activarse (Positive)

1. **Prompt**: "Diseña el contrato REST paginado para `GET /api/v1/orders` con filtros, formato de error RFC 9457 e idempotencia en el `POST`."
   - **Resultado esperado**: Activa `api-contract-design` y define envelope `{ data, meta }`, `application/problem+json` y `Idempotency-Key`.
2. **Prompt**: "Align OpenAPI DTOs between our NestJS backend and Angular client using minor currency units and ISO-8601 UTC dates."
   - **Resultado esperado**: Activa `api-contract-design` y propone Swagger + `openapi-typescript` con `totalCents` e ISO-8601 UTC.

## NO debe activarse (Negative)

3. **Prompt**: "Arregla un bug de estilos BEM donde el botón de cancelar se desborda en móvil."
   - **Resultado esperado**: NO activa `api-contract-design`; debe activar `angular-signals-expert`.
4. **Prompt**: "Configura un Dockerfile multi-stage con Nginx unprivileged para desplegar el frontend."
   - **Resultado esperado**: NO activa `api-contract-design`; debe activar `docker-infra-expert`.
