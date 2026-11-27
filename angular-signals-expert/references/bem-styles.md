# Strict BEM Styling Guide (SCSS)

Every Angular component must use **BEM (Block, Element, Modifier)** in SCSS with Angular's default `ViewEncapsulation.Emulated` and CSS Custom Properties for design tokens.

---

## Naming Convention

```text
.block                    // Standalone semantic component root (kebab-case)
.block__element           // Child part belonging strictly to the block
.block--modifier          // Visual/state variant of the block
.block__element--modifier // Visual/state variant of a specific element
```

### Examples
- Block: `.user-card`, `.order-summary`, `.filter-bar`
- Element: `.user-card__header`, `.user-card__avatar`, `.user-card__actions`
- Modifier: `.user-card--selected`, `.user-card--compact`, `.user-card__status--active`

---

## Non-Negotiable SCSS Rules

1. **Single Block per Component**: One component stylesheet owns one primary `.block` matching its semantic role.
2. **Flat Specificity (Max 1 BEM Nesting Level)**:
   - Use SCSS `&__element` and `&--modifier` directly under `.block` so compiled selectors stay flat (`.user-card__title`, specificity `0,1,0`).
   - **Never** nest elements inside elements (`.user-card__header__title` is invalid — flatten to `.user-card__title`).
   - **Never** create descendant chains like `.user-card .user-card__header .user-card__title`.
3. **No Bare Tag or ID Selectors**: Style via BEM classes, not `div`, `span`, `h2`, `ul`, or `#header`.
4. **No `::ng-deep` and No `!important`**: If a child component needs visual customization, expose CSS Custom Properties (`--btn-bg`) or a signal `input()` mapped to a BEM modifier.
5. **Use `:host` for Component Layout**: Define `display: block;` (or `flex`/`grid`) and external spacing hooks on `:host`, never on the parent leaking into the child.
6. **Design Tokens via CSS Custom Properties**: Consume `--color-*`, `--space-*`, `--radius-*`, `--font-*` defined in `src/styles/_tokens.scss` instead of hardcoding hex colors or magic pixel values.

---

## Correct vs. Incorrect SCSS

### Good (Flat BEM + Tokens + `:host`)

```scss
:host {
  display: block;
}

.user-card {
  display: flex;
  align-items: center;
  gap: var(--space-md, 1rem);
  padding: var(--space-md, 1rem);
  background-color: var(--color-surface, #ffffff);
  border: 1px solid var(--color-border, #e2e8f0);
  border-radius: var(--radius-md, 0.5rem);

  &--selected {
    border-color: var(--color-primary, #2563eb);
    background-color: var(--color-primary-subtle, #eff6ff);
  }

  &--disabled {
    opacity: 0.6;
    pointer-events: none;
  }

  &__avatar {
    width: 3rem;
    height: 3rem;
    border-radius: 50%;
    object-fit: cover;
  }

  &__body {
    flex: 1;
    min-width: 0;
  }

  &__name {
    margin: 0;
    font-size: var(--font-size-md, 1rem);
    font-weight: 600;
    color: var(--color-text-primary, #0f172a);
  }

  &__status {
    display: inline-block;
    padding: var(--space-2xs, 0.125rem) var(--space-xs, 0.5rem);
    border-radius: var(--radius-full, 9999px);
    font-size: var(--font-size-xs, 0.75rem);

    &--active {
      background-color: var(--color-success-subtle, #dcfce7);
      color: var(--color-success-text, #166534);
    }

    &--inactive {
      background-color: var(--color-muted-subtle, #f1f5f9);
      color: var(--color-muted-text, #475569);
    }
  }
}
```

### Bad (Avoid All of These)

```scss
// BAD: Deep nesting, bare HTML tags, double elements, ::ng-deep, hardcoded values
.user-card {
  div {
    .header {
      h3 { color: #333; }
    }
  }
  &__header__title { font-weight: bold !important; }
  ::ng-deep .child-btn { background: red; }
}
```

---

## Binding BEM Modifiers to Signals in Templates

Use Angular's `[class.<modifier>]` bindings (cleaner and faster than `ngClass`, and requires no `CommonModule` import):

```html
<article
  class="user-card"
  [class.user-card--selected]="selected()"
  [class.user-card--disabled]="disabled()"
>
  <img class="user-card__avatar" [src]="user().avatarUrl" [alt]="user().name" />

  <div class="user-card__body">
    <h3 class="user-card__name">{{ user().name }}</h3>
    <span
      class="user-card__status"
      [class.user-card__status--active]="user().active"
      [class.user-card__status--inactive]="!user().active"
    >
      {{ user().active ? 'Active' : 'Inactive' }}
    </span>
  </div>
</article>
```

### Dynamic Enum Modifiers via `computed()`
When a component has mutually exclusive variants (e.g., `size: 'sm' | 'md' | 'lg'`), compute the modifier class cleanly:

```ts
readonly size = input<'sm' | 'md' | 'lg'>('md');
readonly hostClasses = computed(() => `btn btn--${this.size()}`);
```

---

## Responsive & Interactive States

Keep pseudo-classes (`&:hover`, `&:focus-visible`) and media queries directly inside the relevant BEM block or element:

```scss
.user-card {
  &__action {
    cursor: pointer;

    &:hover {
      background-color: var(--color-surface-hover, #f8fafc);
    }

    &:focus-visible {
      outline: 2px solid var(--color-focus-ring, #2563eb);
      outline-offset: 2px;
    }
  }

  @media (max-width: 640px) {
    flex-direction: column;
    align-items: flex-start;
  }
}
```
