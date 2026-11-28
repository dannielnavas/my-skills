# Propuesta Opcional: Complementar Auditorías Angular/TypeScript con `angular-eslint`

Los scripts `scripts/audit-*.sh` de este repositorio son deliberadamente ligeros y sin dependencias, pero al basarse en expresiones regulares por línea tienen limitaciones conocidas (por ejemplo, comentarios multilínea, literales de string o análisis semántico de AST).

En proyectos Angular y TypeScript que ya utilizan **ESLint** (o `angular-eslint`), es recomendable complementar —**no imponer**— los scripts de auditoría con reglas basadas en AST.

---

## ¿Cuándo conviene adoptar estas reglas?

- **Conviene**: en equipos con Angular 18+/19+/20+ que ya ejecutan `ng lint` en CI y quieren feedback inmediato en el IDE sin falsos positivos por comentarios o strings.
- **No es obligatorio**: en proyectos sin ESLint configurado o en repositorios legacy donde conviene introducir cambios gradualmente sin bloquear PRs no relacionados.

---

## Reglas sugeridas (referencia para `eslint.config.js`)

```js
// Fragmento orientativo — adaptar a las versiones instaladas de angular-eslint y typescript-eslint
export default [
  {
    files: ['**/*.ts'],
    rules: {
      // Equivalente AST a checks de angular-signals-expert
      '@angular-eslint/prefer-on-push-component-change-detection': 'error',
      '@angular-eslint/prefer-standalone': 'error',
      '@angular-eslint/prefer-inject': 'warn',

      // Equivalente AST a checks de clean-code-solid-kiss
      '@typescript-eslint/no-explicit-any': 'error',
      '@typescript-eslint/ban-ts-comment': ['error', { 'ts-ignore': true, 'ts-nocheck': true }],

      // Restricciones puntuales con no-restricted-syntax (sin falsos positivos en comentarios)
      'no-restricted-syntax': [
        'error',
        {
          selector: "NewExpression[callee.name='BehaviorSubject']",
          message: 'Prefer native signal() in Signal Stores over BehaviorSubject for state.',
        },
        {
          selector: "CallExpression[callee.property.name='subscribe']",
          message: 'Avoid .subscribe() inside components; bridge streams at the data-access boundary.',
        },
      ],
    },
  },
  {
    files: ['**/*.html'],
    rules: {
      // Equivalente AST a checks de angular-signals-expert y ui-accessibility-expert
      '@angular-eslint/template/prefer-control-flow': 'error',
      '@angular-eslint/template/alt-text': 'error',
      '@angular-eslint/template/click-events-have-key-events': 'error',
      '@angular-eslint/template/no-positive-tabindex': 'error',
    },
  },
];
```

---

## Cómo combinar ambos enfoques

1. **En el IDE y CI del proyecto destino**: `angular-eslint` / `typescript-eslint` ofrece análisis AST preciso sin falsos positivos.
2. **En validaciones rápidas o proyectos sin ESLint**: los scripts `audit-*.sh` siguen funcionando con cero dependencias y permiten auditar carpetas puntuales en segundos.
