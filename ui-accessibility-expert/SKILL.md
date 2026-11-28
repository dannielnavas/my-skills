---
name: ui-accessibility-expert
description: >-
  Expert guide for building WCAG 2.1 AA accessible Angular UI components with
  semantic HTML, keyboard navigation, ARIA attributes, focus management,
  contrast compliance, and async live regions. Use when building dialogs,
  forms, or auditing HTML/SCSS templates for accessibility. Do NOT use for
  Angular Signal Store architecture or RxJS migrations (use
  angular-signals-expert), backend APIs, or E2E test suites.
---

# UI Accessibility Expert (WCAG 2.1 AA for Angular)

Build inclusive **Angular** interfaces that work seamlessly with keyboards, screen readers, and assistive technologies while complementing `angular-signals-expert` and strict BEM SCSS.

---

## Non-Negotiable Rules

1. **Semantic HTML First**: Use `<button>`, `<a href>`, `<nav>`, `<main>`, `<header>`, `<label>`, and native `<dialog>` instead of clickable `<div>` or `<span>` elements.
2. **Every Interactive Control Has an Accessible Name**: Icon-only buttons must have `aria-label`; every `<input>`, `<select>`, and `<textarea>` must be linked to a `<label for>` or `aria-labelledby`.
3. **Full Keyboard Operability & Visible Focus**: Every action reachable by mouse must work via `Tab`, `Shift+Tab`, `Enter`, `Space`, and `Escape`. Never remove focus outlines (`outline: none`) without providing a clear `:focus-visible` ring.
4. **Live Regions for Async States**: Announce status updates with `role="status"` (`aria-live="polite"`) and errors with `role="alert"` (`aria-live="assertive"`).
5. **Contrast & Motion Respect**: Maintain at least **4.5:1** text contrast (3:1 for large text/UI components) and honor `@media (prefers-reduced-motion: reduce)` for animations.
6. **Meaningful `alt` Text**: Informative images require descriptive `alt`; purely decorative images and SVG icons require `alt=""` or `aria-hidden="true"`.

---

## Accessibility Workflow

### 1. Structure Landmarks & Headings
- Include a skip link (`Skip to main content`), one `<main>`, and sequential heading levels (`h1` → `h2` → `h3` without skipping).
- Read [wcag-angular-patterns.md](./references/wcag-angular-patterns.md).

### 2. Implement Accessible Interactive Components
- Use native `<dialog>` or CDK `cdkTrapFocus` for modals, restore focus to the trigger element on close, and close on `Escape`.
- Bind form validation errors via `aria-invalid` and `aria-describedby`.
- Review [accessible-dialog.component.ts](./examples/accessible-dialog.component.ts).

### 3. Audit Templates Automatically
- Run the accessibility static checker against Angular templates:
  ```bash
  ./scripts/audit-a11y.sh <path-to-src>
  ```

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Inspect existing UI primitives, design tokens, SCSS conventions, and Angular CDK/component library usage in `package.json` before proposing new components.
- **Respect Installed Versions & Dependencies**: Reuse existing UI primitives and focus/dialog utilities already installed instead of adding new accessibility libraries without justification.
- **Stay Within Scope**: Apply WCAG fixes to the components and templates in scope without refactoring unrelated pages or visual styles.
- **Report Real Verification**: Report exact commands run (`./scripts/audit-a11y.sh`, component/E2E tests) and real results; note that static template checks do not replace keyboard navigation or screen-reader verification.

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| WCAG 2.1 AA checklist & Angular ARIA/keyboard patterns | [references/wcag-angular-patterns.md](./references/wcag-angular-patterns.md) |

## Examples & Scripts

- [examples/accessible-dialog.component.ts](./examples/accessible-dialog.component.ts) — Accessible Angular Signal dialog component with keyboard and ARIA support
- [scripts/audit-a11y.sh](./scripts/audit-a11y.sh) — Automated static accessibility audit for Angular HTML templates and SCSS

---

Verified with: TODO (no `package.json` in repo; confirm exact `@angular/core` and `@angular/cdk` versions in target project) (2026-11-27)
