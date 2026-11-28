# Evals: `nestjs-clean-architecture`

## Debe activarse (Positive)

1. **Prompt**: "Implementa el módulo `orders` en NestJS con controlador delgado, `CreateOrderUseCase`, DTOs con `class-validator` y repositorio."
   - **Resultado esperado**: Activa `nestjs-clean-architecture` y separa `presentation/`, `application/`, `domain/` e `infrastructure/`.
2. **Prompt**: "Audit our NestJS backend to remove scattered `process.env` reads, `forwardRef()`, and direct Prisma calls inside controllers."
   - **Resultado esperado**: Activa `nestjs-clean-architecture` y aplica `audit-nestjs-rules.sh` junto con configuración tipada y puertos.

## NO debe activarse (Negative)

3. **Prompt**: "Crea un Signal Store en Angular para filtrar y seleccionar productos sin usar `BehaviorSubject`."
   - **Resultado esperado**: NO activa `nestjs-clean-architecture`; debe activar `angular-signals-expert`.
4. **Prompt**: "Mejora la accesibilidad por teclado y los atributos `aria-describedby` del formulario de registro."
   - **Resultado esperado**: NO activa `nestjs-clean-architecture`; debe activar `ui-accessibility-expert`.
