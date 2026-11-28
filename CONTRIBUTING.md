# Guía de Contribución (`my-skills`)

¡Gracias por contribuir a `my-skills`! Este repositorio mantiene una colección de **Agent Skills** autocontenidas para desarrollo full-stack con **Angular (Signals)**, **NestJS**, **Vitest**, **Playwright/Cypress**, **GitHub Actions** y **Docker/Infraestructura**.

Para la referencia completa orientada a agentes y convenciones detalladas, consulta también [AGENTS.md](./AGENTS.md).

---

## Cómo Proponer o Agregar una Skill

1. **Crea una rama** desde `main` usando un nombre descriptivo:
   - `feat/<nombre-skill>` para nuevas skills
   - `fix/<descripcion-corta>` para correcciones en scripts o reglas
   - `docs/<descripcion-corta>` para mejoras de documentación
2. **Estructura la carpeta** en la raíz usando `kebab-case/`:
   ```text
   <nombre-skill>/
   ├── SKILL.md        # Frontmatter YAML válido (< 120 líneas, en inglés técnico)
   ├── references/     # Guías técnicas detalladas bajo demanda
   ├── examples/       # Ejemplos mínimos y limpios
   └── scripts/        # Script Bash ejecutable (exit 0 / 1 / 2)
   ```
3. **Agrega pruebas y evaluación**:
   - Prompts positivos y negativos en `evals/<nombre-skill>.md`.
   - Fixtures `good/` y `bad/` en `tests/fixtures/<nombre-skill>/` e integración en [tests/run-audit-tests.sh](./tests/run-audit-tests.sh).
4. **Registra la skill** en:
   - [README.md](./README.md)
   - [docs/skill-selection-and-validation.md](./docs/skill-selection-and-validation.md)
   - [templates/copilot-instructions.md](./templates/copilot-instructions.md)
   - [.claude-plugin/marketplace.json](./.claude-plugin/marketplace.json)

---

## Convenciones de Idioma

- **Contenido interno de skills** (`SKILL.md`, `references/`, `examples/`, `scripts/`): inglés técnico claro para máxima compatibilidad entre agentes.
- **Documentación del repositorio** (`README.md`, `AGENTS.md`, `CONTRIBUTING.md`, `docs/`, `evals/`, plantillas de GitHub): español.

---

## Validación Obligatoria Antes de Abrir un PR

Ejecuta estas verificaciones localmente antes de subir cambios:

```bash
# 1. Sintaxis y permisos de scripts Bash
while IFS= read -r -d '' s; do bash -n "$s" && test -x "$s"; done < <(find . -type f -name '*.sh' -not -path './.git/*' -print0)

# 2. ShellCheck (si está instalado)
find . -type f -name '*.sh' -not -path './.git/*' -print0 | xargs -0 shellcheck

# 3. Suite de fixtures good/ y bad/
./tests/run-audit-tests.sh
```

---

## Commits y Pull Requests

- Usa **Conventional Commits** (`feat:`, `fix:`, `docs:`, `chore:`, `ci:`, `test:`, `refactor:`).
- Mantén cada PR enfocado en un único cambio lógico (una skill, una corrección o una mejora acotada).
- Completa la plantilla de Pull Request indicando qué comandos ejecutaste y sus resultados reales.
