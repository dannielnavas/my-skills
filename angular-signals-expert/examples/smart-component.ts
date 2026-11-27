// Reference Example: Smart Container Component (features/users/feature/users-page.component.ts)
// - Standalone + ChangeDetectionStrategy.OnPush (Zoneless-ready)
// - Uses inject() and component-scoped Native Signal Store
// - Built-in control flow (@if, @for with track, @empty)
// - Zero .subscribe() calls

import {
  ChangeDetectionStrategy,
  Component,
  inject,
  OnInit,
} from '@angular/core';
import { UserFilter, UsersStore } from './feature-store';
import { UserCardComponent } from './dumb-component';

@Component({
  selector: 'app-users-page',
  imports: [UserCardComponent],
  providers: [UsersStore],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <section class="users-page">
      <header class="users-page__header">
        <h1 class="users-page__title">
          Team Members ({{ store.activeCount() }} active)
        </h1>

        <div class="users-page__controls">
          <input
            class="users-page__search"
            type="search"
            placeholder="Search by name or email..."
            aria-label="Search team members"
            [value]="store.search()"
            (input)="onSearchInput($event)"
          />

          <div class="users-page__filters" role="group" aria-label="Filter users">
            @for (option of filterOptions; track option) {
              <button
                type="button"
                class="users-page__filter-btn"
                [class.users-page__filter-btn--active]="store.filter() === option"
                (click)="store.setFilter(option)"
              >
                {{ option }}
              </button>
            }
          </div>
        </div>
      </header>

      @if (store.error(); as errorMessage) {
        <p class="users-page__error" role="alert">{{ errorMessage }}</p>
      }

      @if (store.loading()) {
        <p class="users-page__status" role="status">Loading team members...</p>
      } @else {
        <div class="users-page__grid">
          @for (user of store.filteredUsers(); track user.id) {
            <app-user-card
              [user]="user"
              [selected]="store.selectedId() === user.id"
              (cardSelected)="store.selectUser($event)"
              (statusToggled)="store.toggleActive($event)"
            />
          } @empty {
            <p class="users-page__empty">No team members match your filters.</p>
          }
        </div>
      }
    </section>
  `,
})
export class UsersPageComponent implements OnInit {
  protected readonly store = inject(UsersStore);
  protected readonly filterOptions: readonly UserFilter[] = [
    'all',
    'active',
    'inactive',
  ];

  ngOnInit(): void {
    void this.store.load();
  }

  protected onSearchInput(event: Event): void {
    const input = event.target as HTMLInputElement;
    this.store.setSearch(input.value);
  }
}
