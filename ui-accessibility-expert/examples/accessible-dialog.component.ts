// Reference Example: Accessible Angular Dialog Component (Signals + Native <dialog>)
import {
  ChangeDetectionStrategy,
  Component,
  ElementRef,
  effect,
  input,
  output,
  viewChild,
} from '@angular/core';

@Component({
  selector: 'app-confirm-dialog',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <dialog
      #dialogEl
      class="confirm-dialog"
      [attr.aria-labelledby]="titleId"
      [attr.aria-describedby]="descId"
      (cancel)="onNativeCancel($event)"
    >
      <header class="confirm-dialog__header">
        <h2 [id]="titleId" class="confirm-dialog__title">{{ title() }}</h2>
        <button
          type="button"
          class="confirm-dialog__close"
          aria-label="Close dialog"
          (click)="closed.emit()"
        >
          <span aria-hidden="true">×</span>
        </button>
      </header>

      <p [id]="descId" class="confirm-dialog__body">{{ message() }}</p>

      @if (errorMessage()) {
        <p class="confirm-dialog__error" role="alert">{{ errorMessage() }}</p>
      }

      <footer class="confirm-dialog__actions">
        <button type="button" class="confirm-dialog__btn" (click)="closed.emit()">
          Cancel
        </button>
        <button
          type="button"
          class="confirm-dialog__btn confirm-dialog__btn--danger"
          [disabled]="submitting()"
          [attr.aria-busy]="submitting()"
          (click)="confirmed.emit()"
        >
          {{ submitting() ? 'Processing...' : confirmLabel() }}
        </button>
      </footer>
    </dialog>
  `,
})
export class ConfirmDialogComponent {
  readonly open = input.required<boolean>();
  readonly title = input.required<string>();
  readonly message = input.required<string>();
  readonly confirmLabel = input('Confirm');
  readonly submitting = input(false);
  readonly errorMessage = input<string | null>(null);

  readonly confirmed = output<void>();
  readonly closed = output<void>();

  readonly titleId = 'confirm-dialog-title';
  readonly descId = 'confirm-dialog-desc';

  readonly #dialogEl = viewChild<ElementRef<HTMLDialogElement>>('dialogEl');

  constructor() {
    effect(() => {
      const dialog = this.#dialogEl()?.nativeElement;
      if (!dialog) return;

      if (this.open() && !dialog.open) {
        dialog.showModal();
      } else if (!this.open() && dialog.open) {
        dialog.close();
      }
    });
  }

  protected onNativeCancel(event: Event): void {
    event.preventDefault();
    if (!this.submitting()) {
      this.closed.emit();
    }
  }
}
