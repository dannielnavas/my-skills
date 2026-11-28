## Resumen

- **Tipo de cambio**: `feat` / `fix` / `docs` / `chore` / `ci` / `test`
- **Qué cambia**: describe brevemente el objetivo y los archivos principales modificados.

## Checklist de Validación

- [ ] Todos los scripts `.sh` tienen permiso `+x` y pasan `bash -n` (y `shellcheck` si está disponible).
- [ ] Si se agregó o modificó una skill:
  - [ ] `SKILL.md` tiene frontmatter YAML válido (`name` igual a la carpeta, `description` en inglés con exclusiones `Do NOT use for ...`) y menos de 120 líneas.
  - [ ] No hay enlaces relativos externos (`../`) dentro de `SKILL.md`.
  - [ ] Se actualizaron `README.md`, `docs/skill-selection-and-validation.md`, `templates/copilot-instructions.md` y `.claude-plugin/marketplace.json`.
  - [ ] Se agregaron/actualizaron fixtures en `tests/fixtures/` y `evals/`.
- [ ] Se ejecutó `./tests/run-audit-tests.sh` y todas las pruebas pasaron.
- [ ] Los enlaces relativos en Markdown apuntan a archivos existentes.

## Verificación Real Ejecutada

Pega aquí los comandos ejecutados y su resultado real:

```bash
# Ejemplo:
# ./tests/run-audit-tests.sh
```
