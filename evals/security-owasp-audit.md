# Evals: `security-owasp-audit`

## Debe activarse (Positive)

1. **Prompt**: "Haz una auditoría OWASP Top 10 del flujo de autenticación y permisos RBAC/multi-tenant entre NestJS y Angular."
   - **Resultado esperado**: Activa `security-owasp-audit`, verifica A01–A10 (tenant isolation, Helmet, CORS, cookies HttpOnly, SSRF) y ejecuta `audit-security.sh`.
2. **Prompt**: "Harden our NestJS bootstrap with Helmet, strict CORS allowlist, rate limiting, and check for hardcoded secrets or unsafe raw SQL."
   - **Resultado esperado**: Activa `security-owasp-audit` y aplica configuración segura sin `origin: '*'` ni `$queryRawUnsafe`.

## NO debe activarse (Negative)

3. **Prompt**: "Cambia el espaciado BEM y los colores del componente de tarjeta de producto en SCSS."
   - **Resultado esperado**: NO activa `security-owasp-audit`; debe activar `angular-signals-expert`.
4. **Prompt**: "Agrega `alt` a las imágenes y corrige el orden de tabulación en la barra de navegación."
   - **Resultado esperado**: NO activa `security-owasp-audit`; debe activar `ui-accessibility-expert`.
