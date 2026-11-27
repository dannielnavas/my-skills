// Reference Example: Dumb Presentational Component (features/users/ui/user-card.component.ts)
// - Pure UI: zero store, router, or HTTP dependencies
// - Signal-based input.required(), input(), computed(), and output()
// - Strict BEM classes bound declaratively via [class.<modifier>]

import {
  booleanAttribute,
  ChangeDetectionStrategy,
  Component,
  computed,
  input,
  output,
} from '@angular/core';
import { User } from './feature-store';

@Component({
  selector: 'app-user-card',
  changeDetection: ChangeDetectionStrategy.OnPush,
  styleUrl: './dumb-component.scss',
  template: `
    <article
      class="user-card"
      [class.user-card--selected]="selected()"
      [class.user-card--inactive]="!user().active"
    >
      <div class="user-card__avatar" aria-hidden="true">
        {{ initials() }}
      </div>

      <div class="user-card__content">
        <h2 class="user-card__name">{{ user().name }}</h2>
        <p class="user-card__email">{{ user().email }}</p>
        <span
          class="user-card__badge"
          [class.user-card__badge--admin]="user().role === 'admin'"
        >
          {{ user().role }}
        </span>
      </div>

      <div class="user-card__actions">
        <button
          type="button"
          class="user-card__button"
          (click)="cardSelected.emit(user().id)"
        >
          Details
        </button>

        <button
          type="button"
          class="user-card__button user-card__button--secondary"
          (click)="statusToggled.emit(user().id)"
        >
          {{ user().active ? 'Deactivate' : 'Activate' }}
        </button>
      </div>
    </article>
  `,
})
export class UserCardComponent {
  readonly user = input.required<User>();
  readonly selected = input(false, { transform: booleanAttribute });

  readonly cardSelected = output<string>();
  readonly statusToggled = output<string>();

  protected readonly initials = computed(() =>
    this.user()
      .name.split(' ')
      .filter(Boolean)
      .slice(0, 2)
      .map((part) => part[0].toUpperCase())
      .join('')
  );
}
