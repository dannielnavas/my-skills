# My Skills — Agent Skills Collection

Repositorio de **Agent Skills** reutilizables diseñadas para extender las capacidades de agentes de desarrollo con IA (Antigravity, Claude Code, Cursor, Codex, entre otros compatibles con el estándar abierto de Agent Skills).

---

## Skills disponibles

| Skill | Descripción | Documentación |
| :--- | :--- | :--- |
| **`angular-signals-expert`** | Guía experta para diseñar, implementar, refactorizar y auditar aplicaciones **Angular 19/20+** con enfoque **Signals-first**, RxJS estrictamente mínimo, **Signal Stores nativos**, arquitectura **Standalone + Zoneless** y estilos **BEM SCSS** estrictos. | [SKILL.md](./angular-signals-expert/SKILL.md) |

---

## Instalación

### Opción 1: Con Skills CLI (Recomendado)

Requiere Node.js (`npx`). Puedes instalar las skills directamente desde GitHub usando el ecosistema [skills.sh](https://skills.sh/):

```bash
# Instalar todas las skills del repositorio (interactivo)
npx skills add dannielnavas/my-skill

# Instalar una skill específica
npx skills add dannielnavas/my-skill@angular-signals-expert

# Instalar de forma global (nivel de usuario) sin confirmación interactiva
npx skills add dannielnavas/my-skill@angular-signals-expert -g -y
```

Para mantener tus skills actualizadas más adelante:

```bash
npx skills update
```

### Opción 2: Instalación manual

Si prefieres clonar el repositorio y copiar la carpeta de la skill manualmente:

```bash
git clone https://github.com/dannielnavas/my-skill.git
```

Luego copia la carpeta `angular-signals-expert/` al directorio de skills de tu agente o proyecto:

| Agente / Herramienta | Ruta global (usuario) | Ruta por proyecto |
| :--- | :--- | :--- |
| **Antigravity / Gemini** | `~/.gemini/config/skills/` | `.agents/skills/` |
| **Claude Code** | `~/.claude/skills/` | `.claude/skills/` |
| **Estándar Agent Skills** | `~/.agents/skills/` | `.agents/skills/` |

Ejemplo para instalación global en Antigravity:

```bash
mkdir -p ~/.gemini/config/skills
cp -r my-skill/angular-signals-expert ~/.gemini/config/skills/
```

---

## Estructura del repositorio

```text
my-skill/
├── README.md
└── angular-signals-expert/
    ├── SKILL.md                         # Instrucciones principales y flujo de trabajo
    ├── references/                      # Guías técnicas detalladas (carga bajo demanda)
    │   ├── architecture.md              # Estructura feature-first, Standalone, Zoneless, DI y Routing
    │   ├── signals-first.md             # Signals, computed, linkedSignal, httpResource y Signal Stores
    │   ├── minimal-rxjs.md              # Matriz de reemplazo de RxJS y fronteras permitidas
    │   ├── bem-styles.md                # BEM estricto en SCSS, :host y tokens CSS
    │   └── quality-and-testing.md       # Strict mode, testing con Signals, rendimiento y accesibilidad
    ├── examples/                        # Implementaciones de referencia listas para consultar
    │   ├── feature-store.ts             # Signal Store nativo con estado asíncrono y selectores computed()
    │   ├── smart-component.ts           # Componente contenedor (OnPush, inject(), @if/@for)
    │   ├── dumb-component.ts            # Componente presentacional puro (input(), output(), model())
    │   └── dumb-component.scss          # Estilos BEM estrictos con :host y custom properties
    └── scripts/
        └── audit-angular-rules.sh       # Script automatizado de auditoría de antipatrones
```

---

## Qué incluye `angular-signals-expert`

### Reglas principales
1. **Standalone & Zoneless-Ready**: Sin `NgModule`; todos los componentes usan `ChangeDetectionStrategy.OnPush` y configuración preparada para `provideZonelessChangeDetection()`.
2. **Signals First**: Estado reactivo con `signal()`, `computed()` y `linkedSignal()`, además de APIs modernas de componentes (`input()`, `output()`, `model()`, `viewChild()`, `contentChild()`).
3. **Native Signal Stores**: Estado de cada feature en servicios inyectables con signals privados (`#state`), selectores de solo lectura (`.asReadonly()` / `computed()`) y métodos explícitos de mutación (sin `BehaviorSubject`).
4. **Frontera mínima de RxJS**: RxJS restringido exclusivamente a `data-access/` para flujos asíncronos complejos (`debounceTime` + `switchMap`, WebSockets, reintentos), convertido en la frontera mediante `httpResource()`, `rxResource()`, `toSignal()` o `firstValueFrom()`. Sin `.subscribe()` en componentes.
5. **Sintaxis moderna de Angular**: Uso de `inject()` en lugar de inyección por constructor y control de flujo nativo (`@if`, `@for` con `track`, `@switch`, `@defer`).
6. **BEM estricto en SCSS**: Clases `.block`, `&__element` y `&--modifier`, máximo 1 nivel de anidamiento BEM, sin dobles elementos (`.a__b__c`), sin `::ng-deep`, sin `!important`, sin selectores por ID ni etiquetas HTML sueltas.

---

## Uso

### Con tu agente de IA

Una vez instalada la skill, el agente la detectará automáticamente cuando trabajes en tareas de Angular. Algunos ejemplos de prompts:

- *"Crea una feature `products` en Angular siguiendo arquitectura feature-first con un Signal Store nativo y componentes smart/dumb."*
- *"Migra este servicio basado en `BehaviorSubject` y este componente con `@Input`/`*ngIf` a Angular moderno con Signals."*
- *"Audita la carpeta `src/app` de mi proyecto Angular y corrige las violaciones de buenas prácticas y BEM SCSS."*
- *"Refactoriza estos estilos SCSS para cumplir con BEM estricto y variables CSS."*

### Script de auditoría automatizada

La skill incluye un script Bash para detectar antipatrones directamente sobre cualquier directorio `src` de Angular:

```bash
# Dar permisos de ejecución (solo la primera vez si es necesario)
chmod +x ./angular-signals-expert/scripts/audit-angular-rules.sh

# Ejecutar la auditoría sobre tu proyecto Angular
./angular-signals-expert/scripts/audit-angular-rules.sh /ruta/a/tu-proyecto/src
```

El script verifica automáticamente 8 reglas:
1. Ausencia de decoradores legacy (`@Input`, `@Output`, `@ViewChild`, `@ContentChild`, `@NgModule`).
2. Ausencia de directivas estructurales legacy (`*ngIf`, `*ngFor`, `*ngSwitch`).
3. Ausencia de `BehaviorSubject` en código de producción.
4. Ausencia de `.subscribe()` dentro de archivos `*.component.ts`.
5. Presencia obligatoria de `ChangeDetectionStrategy.OnPush` en todos los `@Component`.
6. Ausencia de `::ng-deep` en hojas de estilo.
7. Ausencia de `!important` en hojas de estilo.
8. Ausencia de violaciones de doble elemento BEM (`__a__b`).

El script finaliza con código de salida `0` si no hay violaciones o `1` si encuentra incumplimientos (útil para integrarlo en pipelines de CI/CD o hooks de Git).

---

## Cómo agregar nuevas skills

Para añadir una nueva skill a este repositorio:

1. Crea una nueva carpeta en la raíz con el nombre de la skill en `kebab-case` (por ejemplo, `mi-nueva-skill/`).
2. Agrega un archivo `SKILL.md` con frontmatter YAML (`name` y `description`) y las instrucciones principales.
3. Opcionalmente, organiza material de apoyo en subcarpetas estándar: `references/`, `examples/` y `scripts/`.
4. Registra la nueva skill en la tabla de **Skills disponibles** de este `README.md`.
