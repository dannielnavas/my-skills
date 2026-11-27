# WCAG 2.1 AA Patterns for Angular

## Form Accessibility Pattern

```html
<div class="form-field">
  <label class="form-field__label" for="cancel-reason">Cancellation reason</label>
  <textarea
    id="cancel-reason"
    class="form-field__input"
    [attr.aria-invalid]="hasError()"
    [attr.aria-describedby]="hasError() ? 'cancel-reason-error' : null"
  ></textarea>
  @if (hasError()) {
    <p id="cancel-reason-error" class="form-field__error" role="alert">
      Reason must be at least 5 characters.
    </p>
  }
</div>
```

---

## Focus & Reduced Motion in BEM SCSS

```scss
.action-btn {
  &:focus-visible {
    outline: 2px solid var(--color-focus-ring);
    outline-offset: 2px;
  }
}

@media (prefers-reduced-motion: reduce) {
  .action-btn {
    transition: none;
  }
}
```

---

## Async State Announcements

- **Loading**: Set `aria-busy="true"` on the container and disable duplicate submits with `[disabled]="loading()"`.
- **Toast / Confirmation**: Render inside `role="status"` (`aria-live="polite"`).
- **Error Banner**: Render inside `role="alert"` (`aria-live="assertive"`).
