# AGENTS.md — Guía para Agentes en `my-skills`

## Propósito del repositorio

`my-skills` es una colección de **Agent Skills** reutilizables para un flujo de desarrollo full-stack centrado en **Angular (Signals)**, **NestJS**, **Vitest**, **Playwright/Cypress**, **GitHub Actions** y **Docker/Infraestructura**. Cada skill es autocontenida y sigue el estándar abierto de Agent Skills (`SKILL.md` + `references/` + `examples/` + `scripts/`).

---

## Convenciones generales

- **Idioma**:
  - El contenido interno de cada skill (`SKILL.md`, `references/`, `examples/`, `scripts/`) se escribe en inglés técnico claro para máxima compatibilidad entre agentes.
  - La documentación orientada al usuario del repositorio (`README.md`, `AGENTS.md`, `docs/`, `templates/feature-vertical-slice-template.md`) se mantiene en español.
- **Independencia**: cada skill debe poder instalarse de forma aislada (`~/.copilot/skills/`, `~/.claude/skills/`, `~/.config/opencode/skills/`, `~/.agents/skills/`). No uses enlaces relativos hacia afuera (`../`) dentro de un `SKILL.md`.
- **Concisión**: mantén `SKILL.md` por debajo de 120 líneas (idealmente < 100 líneas); mueve guías extensas a `references/` y código completo a `examples/`.
- **Adaptación a proyectos existentes**: toda skill debe indicar inspeccionar configuración y versiones reales del proyecto destino, respetar dependencias instaladas, no imponer cambios fuera de alcance y reportar únicamente comandos ejecutados con sus resultados reales.

---

## Cómo agregar una nueva skill

1. Crea una carpeta en la raíz en formato `kebab-case/` (ejemplo: `angular-performance-expert/`).
2. Crea `SKILL.md` con frontmatter YAML válido:
   - `name`: exactamente igual al nombre de la carpeta.
   - `description`: en inglés, un solo párrafo (`>-`), explicando cuándo activarla y qué casos excluir (`Do NOT use for ...`).
3. Organiza el material de apoyo en:
   - `references/`: documentación técnica profunda cargada bajo demanda.
   - `examples/`: código o configuraciones mínimas y limpias.
   - `scripts/`: script Bash ejecutable (`chmod +x`, `set -euo pipefail`, exit `0` si pasa, `1` si hay violaciones, `2` si el uso es inválido).
4. Registra la nueva skill en:
   - [README.md](./README.md) (catálogo, tabla de scripts y árbol de estructura).
   - [docs/skill-selection-and-validation.md](./docs/skill-selection-and-validation.md).
   - [templates/copilot-instructions.md](./templates/copilot-instructions.md) (y manifiestos de plugins si aplica).

---

## Qué validar antes de hacer commit

Ejecuta y verifica realmente antes de commitear (y reporta si alguna herramienta no está instalada):

1. **Sintaxis y permisos de scripts Bash**:
   ```bash
   for s in ./scripts/*.sh ./*/scripts/*.sh; do bash -n "$s" && test -x "$s"; done
   ```
   Si `shellcheck` está instalado, ejecútalo también sobre todos los `.sh`.
2. **Frontmatter y estructura de skills**:
   - Verificar que cada `SKILL.md` tenga `name` igual al nombre de su carpeta y `description` presente y no vacía.
3. **Pruebas de scripts de auditoría**:
   - Ejecutar los scripts de auditoría sobre sus `examples/` y, cuando exista `tests/run-audit-tests.sh`, ejecutar la suite completa de fixtures `good/` y `bad/`.
4. **Enlaces relativos**:
   - Comprobar que todos los enlaces relativos en `README.md`, `AGENTS.md`, `docs/`, `templates/` y `*/SKILL.md` apunten a archivos existentes.
5. **Commits**:
   - Usar **Conventional Commits** (`feat:`, `fix:`, `docs:`, `chore:`, `ci:`, `test:`, `refactor:`).
