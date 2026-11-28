# My Skills — Full-Stack Agent Skills Collection

[![Validate Skills Repository](https://github.com/dannielnavas/my-skills/actions/workflows/validate.yml/badge.svg)](https://github.com/dannielnavas/my-skills/actions/workflows/validate.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Agent Skills](https://img.shields.io/badge/Agent%20Skills-13-brightgreen.svg)](#catálogo-de-skills-13)

Colección de **Agent Skills** diseñadas para cubrir un flujo completo de desarrollo full-stack con **Angular (Signals)**, **NestJS**, **Vitest**, **Playwright / Cypress**, **GitHub Actions** y **Docker / Infraestructura**. Compatibles con **GitHub Copilot** (VS Code Agent Mode, Copilot CLI y GitHub.com), **OpenCode**, Antigravity, Claude Code, Cursor, Codex y cualquier agente que soporte el estándar abierto de Agent Skills.

---

## Flujo de Desarrollo End-to-End

```mermaid
flowchart LR
    A["1. Especificación<br/>spec-driven-feature"] --> B["2. Backend & API<br/>nestjs-clean-architecture<br/>api-contract-design"]
    B --> C["3. Frontend & UI<br/>angular-signals-expert<br/>ui-accessibility-expert"]
    C --> D["4. Testing & Seguridad<br/>testing-vitest-e2e<br/>security-owasp-audit"]
    D --> E["5. Pre-Push & PRs<br/>pre-push-code-gate<br/>git-pr-craftsman"]
    E --> F["6. CI/CD & Infra<br/>github-actions-cicd<br/>docker-infra-expert"]
```

---

## Catálogo de Skills (13)

| Fase | Skill | Descripción | Guía |
| :--- | :--- | :--- | :--- |
| **1. Especificación** | `spec-driven-feature` | Convierte requerimientos en especificaciones técnicas full-stack (objetivos, non-goals, contratos API, estados UI, casos borde y vertical slices). | [SKILL.md](./spec-driven-feature/SKILL.md) |
| **2. Backend** | `nestjs-clean-architecture` | Arquitectura modular en NestJS: controladores delgados, casos de uso, DTOs estrictos, errores RFC 9457, config tipada y transacciones/migraciones seguras. | [SKILL.md](./nestjs-clean-architecture/SKILL.md) |
| **2. Contratos API** | `api-contract-design` | Diseño REST/OpenAPI consistente entre NestJS y Angular: versionado, paginación estándar, idempotencia, unidades menores de moneda y generación de tipos. | [SKILL.md](./api-contract-design/SKILL.md) |
| **3. Frontend** | `angular-signals-expert` | Angular 19/20+ con enfoque Signals-first, RxJS mínimo, Signal Stores nativos, Standalone + Zoneless y BEM SCSS estricto. | [SKILL.md](./angular-signals-expert/SKILL.md) |
| **3. Performance Angular** | `angular-performance-expert` | Optimización de rendimiento y Core Web Vitals (LCP, INP, CLS) en Angular: budgets, `@defer`, lazy routes, SSR/hidratación y `NgOptimizedImage`. | [SKILL.md](./angular-performance-expert/SKILL.md) |
| **3. Accesibilidad** | `ui-accessibility-expert` | Accesibilidad WCAG 2.1 AA en Angular: HTML semántico, navegación por teclado, foco visible, ARIA y live regions para estados asíncronos. | [SKILL.md](./ui-accessibility-expert/SKILL.md) |
| **3. Diseño & Refactor** | `clean-code-solid-kiss` | Principios SOLID, KISS, YAGNI, DRY (regla de tres), composición sobre herencia y baja complejidad aplicados a TypeScript (Angular y NestJS). | [SKILL.md](./clean-code-solid-kiss/SKILL.md) |
| **4. Testing** | `testing-vitest-e2e` | Pruebas deterministas y anti-flaky: Vitest para unit/integración (Angular + NestJS) y Playwright/Cypress para E2E con selectores accesibles. | [SKILL.md](./testing-vitest-e2e/SKILL.md) |
| **4. Seguridad** | `security-owasp-audit` | Hardening OWASP Top 10 completo (A01–A10) para Angular y NestJS: RBAC/multi-tenant, Helmet, CORS, cookies HttpOnly, integridad, SSRF y secretos. | [SKILL.md](./security-owasp-audit/SKILL.md) |
| **5. Pre-Push Gate** | `pre-push-code-gate` | Valida el código antes de `git push`, genera un archivo de comentarios (`PRE_PUSH_REVIEW.md`) y bloquea el push si quedan mejoras pendientes. | [SKILL.md](./pre-push-code-gate/SKILL.md) |
| **5. Git & PRs** | `git-pr-craftsman` | Conventional Commits, ramas limpias, PRs pequeños enfocados en vertical slices, auto-revisión y code review basado en riesgos. | [SKILL.md](./git-pr-craftsman/SKILL.md) |
| **6. CI/CD** | `github-actions-cicd` | Pipelines en GitHub Actions seguros y rápidos: permisos mínimos, concurrencia, timeouts, caché, Vitest en paralelo y reportes Playwright/Cypress. | [SKILL.md](./github-actions-cicd/SKILL.md) |
| **6. Infraestructura** | `docker-infra-expert` | Dockerfiles multi-stage non-root para NestJS y Angular (Nginx SPA hardened), `docker-compose` reproducible, healthchecks y configuración 12-Factor. | [SKILL.md](./docker-infra-expert/SKILL.md) |

---

## Instalación

### Opción 1: Con Skills CLI (Recomendado)

Requiere Node.js (`npx`). Instala todas las skills del repositorio o solo las que necesites usando [skills.sh](https://skills.sh/):

```bash
# Instalar todas las skills del repositorio (interactivo)
npx skills add dannielnavas/my-skills

# Instalar una skill específica (ejemplo: angular-signals-expert o nestjs-clean-architecture)
npx skills add dannielnavas/my-skills@angular-signals-expert
npx skills add dannielnavas/my-skills@nestjs-clean-architecture

# Instalar de forma global (nivel usuario) sin confirmación interactiva
npx skills add dannielnavas/my-skills -g -y
```

Para actualizar las skills instaladas:

```bash
npx skills update
```

### Opción 2: Instalación para GitHub Copilot (Script incluido)

GitHub Copilot soporta **Agent Skills** de forma nativa en **VS Code (Agent Mode)**, **Copilot CLI** y **GitHub.com**:
- **Nivel usuario (global)**: `~/.copilot/skills/<skill>/SKILL.md`
- **Nivel proyecto (equipo)**: `.github/skills/<skill>/SKILL.md` + `.github/copilot-instructions.md`

Usa el instalador incluido en [`scripts/install-copilot.sh`](./scripts/install-copilot.sh):

```bash
# Instalar todas las skills globalmente para GitHub Copilot (~/.copilot/skills/)
./scripts/install-copilot.sh --global

# Instalar solo skills específicas globalmente
./scripts/install-copilot.sh --global angular-signals-expert nestjs-clean-architecture

# Instalar en un proyecto específico (.github/skills/) e incluir .github/copilot-instructions.md
./scripts/install-copilot.sh --project /ruta/a/tu-proyecto --with-instructions
```

En **GitHub Copilot Chat (VS Code)** las skills se cargan automáticamente según tu prompt o puedes invocarlas directamente con slash command, por ejemplo: `/angular-signals-expert`, `/nestjs-clean-architecture`, `/testing-vitest-e2e`.

### Opción 3: Instalación para OpenCode (Script incluido)

OpenCode descubre automáticamente Agent Skills en:
- **Nivel usuario (global)**: `~/.config/opencode/skills/<skill>/SKILL.md` (también lee `~/.agents/skills/` y `~/.claude/skills/`)
- **Nivel proyecto (equipo)**: `.opencode/skills/<skill>/SKILL.md` (también lee `.claude/skills/`)

Usa el instalador incluido en [`scripts/install-opencode.sh`](./scripts/install-opencode.sh):

```bash
# Instalar todas las skills globalmente para OpenCode (~/.config/opencode/skills/)
./scripts/install-opencode.sh --global

# Instalar solo skills específicas (ej. proyecto solo Angular)
./scripts/install-opencode.sh --global angular-signals-expert ui-accessibility-expert

# Instalar en un proyecto específico (.opencode/skills/)
./scripts/install-opencode.sh --project /ruta/a/tu-proyecto
```

### Opción 4: Instalación para Claude Code (Marketplace o Script)

Puedes instalar la colección directamente desde Claude Code mediante el manifiesto [`.claude-plugin/marketplace.json`](./.claude-plugin/marketplace.json):

```text
/plugin marketplace add dannielnavas/my-skills
/plugin install my-skills@my-skills
```

O usar el script [`scripts/install-claude.sh`](./scripts/install-claude.sh) si prefieres instalar todas o solo algunas skills:

```bash
# Instalar todas las skills globalmente para Claude Code (~/.claude/skills/)
./scripts/install-claude.sh --global

# Instalar solo skills específicas
./scripts/install-claude.sh --global angular-signals-expert nestjs-clean-architecture

# Instalar en un proyecto específico (.claude/skills/)
./scripts/install-claude.sh --project /ruta/a/tu-proyecto
```

### Opción 5: Instalación manual

Clona el repositorio y copia las carpetas de las skills al directorio de tu agente:

```bash
git clone https://github.com/dannielnavas/my-skills.git
```

| Agente / Herramienta | Ruta global (usuario) | Ruta por proyecto |
| :--- | :--- | :--- |
| **GitHub Copilot** | `~/.copilot/skills/` | `.github/skills/` |
| **OpenCode** | `~/.config/opencode/skills/` | `.opencode/skills/` |
| **Antigravity / Gemini** | `~/.gemini/config/skills/` | `.agents/skills/` |
| **Claude Code** | `~/.claude/skills/` | `.claude/skills/` |
| **Estándar Agent Skills** | `~/.agents/skills/` | `.agents/skills/` |

Ejemplo copiando todas las skills a nivel global en GitHub Copilot o Antigravity:

```bash
# GitHub Copilot
mkdir -p ~/.copilot/skills
cp -r my-skills/*-*/ ~/.copilot/skills/

# Antigravity / Gemini
mkdir -p ~/.gemini/config/skills
cp -r my-skills/*-*/ ~/.gemini/config/skills/
```

---

## Uso en un Flujo de Desarrollo Real

- **Plantilla por slices verticales**: [templates/feature-vertical-slice-template.md](./templates/feature-vertical-slice-template.md)
- **Selección de skills por tipo de cambio y niveles de validación**: [docs/skill-selection-and-validation.md](./docs/skill-selection-and-validation.md)
- **Propuesta opcional de reglas AST (`angular-eslint`)**: [docs/angular-eslint-proposal.md](./docs/angular-eslint-proposal.md)
- **Reglas detalladas por skill**: consulta directamente cada `SKILL.md` en el catálogo superior (sin duplicarlas aquí).

---

## Scripts de Auditoría Automatizada

Cada skill incluye un script Bash ejecutable que retorna código `0` si todo pasa o `1` si detecta violaciones (listo para ejecutar en local o dentro de **GitHub Actions**).

> **Importante**: estos scripts buscan patrones estáticos concretos y **no sustituyen** la compilación, las pruebas automatizadas ni la revisión humana del código.

| Skill | Comando | Qué valida |
| :--- | :--- | :--- |
| `spec-driven-feature` | `./spec-driven-feature/scripts/audit-spec.sh <spec.md>` | Secciones obligatorias y formato Given/When/Then |
| `nestjs-clean-architecture` | `./nestjs-clean-architecture/scripts/audit-nestjs-rules.sh <src>` | `process.env`, `@Body(): any`, ORM en controllers, `forwardRef`, `ValidationPipe` |
| `api-contract-design` | `./api-contract-design/scripts/audit-api-contracts.sh <src>` | `@ApiTags`, rutas en kebab-case minúsculas y errores HTTP reales |
| `angular-signals-expert` | `./angular-signals-expert/scripts/audit-angular-rules.sh <src>` | Decoradores/directivas legacy, `BehaviorSubject`, `.subscribe()`, `OnPush`, BEM |
| `angular-performance-expert` | `./angular-performance-expert/scripts/audit-angular-performance.sh <src>` | Imports de `lodash`/`moment`, `<img src>` sin `ngSrc`, `.filter`/`.sort` en templates, rutas eager |
| `ui-accessibility-expert` | `./ui-accessibility-expert/scripts/audit-a11y.sh <src>` | `<div (click)>`, `<img>` sin `alt`, `tabindex` positivo, `outline: none` |
| `clean-code-solid-kiss` | `./clean-code-solid-kiss/scripts/audit-clean-code.sh <src>` | `any` explícitos, `@ts-ignore`/`@ts-nocheck`, `catch {}` vacíos, imports profundos (`../../../../`) |
| `testing-vitest-e2e` | `./testing-vitest-e2e/scripts/audit-test-quality.sh <tests>` | `.only`, `waitForTimeout`, `cy.wait(<ms>)`, XPath, `.skip` |
| `security-owasp-audit` | `./security-owasp-audit/scripts/audit-security.sh <repo>` | Secretos hardcodeados, `bypassSecurityTrust*`, `eval`, SQL inseguro, CORS `*` |
| `pre-push-code-gate` | `./pre-push-code-gate/scripts/audit-pre-push.sh --base main` | Conflictos, secretos, `console.log`/`debugger`, `.only`, `@ts-ignore`, `catch {}`, genera `PRE_PUSH_REVIEW.md` y bloquea el push si hay pendientes |
| `git-pr-craftsman` | `./git-pr-craftsman/scripts/audit-pr-readiness.sh main` | Árbol limpio, debug leftovers, tamaño del diff y Conventional Commits |
| `github-actions-cicd` | `./github-actions-cicd/scripts/audit-workflows.sh .github/workflows` | `permissions:`, `timeout-minutes:`, `npm ci`, `npm audit` y prevención de script injection |
| `docker-infra-expert` | `./docker-infra-expert/scripts/audit-docker-infra.sh <repo>` | Tags `:latest`, usuario `USER` non-root, `HEALTHCHECK`, `.env` en imágenes |

---

## Estructura del Repositorio

```text
my-skills/
├── README.md
├── AGENTS.md                               # Guía estándar para agentes que contribuyen al repo
├── CONTRIBUTING.md                         # Guía de contribución para colaboradores
├── LICENSE                                 # Licencia MIT
├── .gitignore                              # Exclusiones locales (incluye PRE_PUSH_REVIEW.md)
├── .claude-plugin/
│   └── marketplace.json                    # Manifiesto de marketplace/plugin para Claude Code
├── .github/
│   ├── copilot-instructions.md             # Instrucciones de Copilot para este repositorio
│   ├── PULL_REQUEST_TEMPLATE.md            # Plantilla de PR con checklist de validación
│   ├── ISSUE_TEMPLATE/                     # Plantillas de issues (nueva skill / bug)
│   └── workflows/
│       └── validate.yml                    # CI del repo (shellcheck, frontmatter, links y fixtures)
├── docs/
│   ├── angular-eslint-proposal.md          # Propuesta opcional de reglas AST para Angular/TS
│   └── skill-selection-and-validation.md   # Guía de selección de skills y niveles de validación
├── evals/                                  # Prompts positivos/negativos de activación por skill
├── tests/                                  # Fixtures good/bad y runner run-audit-tests.sh
├── templates/
│   ├── copilot-instructions.md             # Plantilla de Copilot para proyectos Angular + NestJS
│   └── feature-vertical-slice-template.md  # Plantilla reutilizable de feature por slices verticales
├── scripts/
│   ├── install-claude.sh                   # Instalador de skills para Claude Code (global o proyecto)
│   ├── install-copilot.sh                  # Instalador de skills para GitHub Copilot (global o proyecto)
│   └── install-opencode.sh                 # Instalador de skills para OpenCode (global o proyecto)
├── spec-driven-feature/                    # Fase 1: Especificación y vertical slices
├── nestjs-clean-architecture/    # Fase 2: Backend NestJS modular
├── api-contract-design/          # Fase 2: Contratos REST + OpenAPI
├── angular-signals-expert/                 # Fase 3: Frontend Angular Signals + BEM
├── angular-performance-expert/             # Fase 3: Performance Angular, @defer, SSR y CWV
├── ui-accessibility-expert/                # Fase 3: Accesibilidad WCAG 2.1 AA
├── clean-code-solid-kiss/        # Transversal: SOLID, KISS, YAGNI y DRY en TypeScript
├── testing-vitest-e2e/           # Fase 4: Vitest + Playwright / Cypress
├── security-owasp-audit/         # Fase 4: Seguridad OWASP Top 10
├── pre-push-code-gate/                     # Fase 5: Gate pre-push con PRE_PUSH_REVIEW.md bloqueante
├── git-pr-craftsman/             # Fase 5: Conventional Commits y PRs
├── github-actions-cicd/          # Fase 6: Pipelines GitHub Actions
└── docker-infra-expert/          # Fase 6: Docker multi-stage e infraestructura
```

Cada carpeta de skill sigue el mismo patrón modular:

```text
<nombre-skill>/
├── SKILL.md           # Frontmatter YAML, reglas no negociables y flujo de trabajo
├── references/        # Documentación técnica profunda (carga bajo demanda)
├── examples/          # Código, plantillas o configuraciones listas para usar
└── scripts/           # Script Bash de auditoría estática (exit 0 / exit 1)
```

---

## Ejemplos de Uso con tu Agente de IA

- *"Usa `spec-driven-feature` para redactar la especificación técnica y los vertical slices de un módulo de facturación."*
- *"Implementa el endpoint `POST /api/v1/orders` en NestJS siguiendo `nestjs-clean-architecture` y `api-contract-design`."*
- *"Crea la vista y Signal Store de órdenes en Angular aplicando `angular-signals-expert` y `ui-accessibility-expert`."*
- *"Agrega pruebas unitarias en Vitest y un flujo E2E en Playwright con `testing-vitest-e2e`."*
- *"Genera el workflow de CI en GitHub Actions y los Dockerfiles multi-stage con `github-actions-cicd` y `docker-infra-expert`."*

---

## Cómo Agregar Nuevas Skills

Consulta la guía de contribución en [CONTRIBUTING.md](./CONTRIBUTING.md) y la guía canónica para agentes en [AGENTS.md](./AGENTS.md) para convenciones, estructura requerida y validaciones obligatorias antes de hacer commit.

---

## Licencia

Distribuido bajo la licencia [MIT](./LICENSE). Copyright (c) 2026 Danniel Navas.
