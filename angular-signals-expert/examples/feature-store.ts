// Reference Example: Native Signal Store (features/users/data-access/users.store.ts)
// - 100% Signals-first state management (no RxJS subjects)
// - Private writable signals, public readonly & computed selectors
// - RxJS minimized to firstValueFrom() at the HTTP boundary

import { HttpClient } from '@angular/common/http';
import { computed, inject, Injectable, signal } from '@angular/core';
import { firstValueFrom } from 'rxjs';

export interface User {
  readonly id: string;
  readonly name: string;
  readonly email: string;
  readonly role: 'admin' | 'member';
  readonly active: boolean;
}

export type UserFilter = 'all' | 'active' | 'inactive';

@Injectable()
export class UsersStore {
  readonly #http = inject(HttpClient);

  // Private writable state (single source of truth)
  readonly #users = signal<readonly User[]>([]);
  readonly #filter = signal<UserFilter>('all');
  readonly #search = signal('');
  readonly #selectedId = signal<string | null>(null);
  readonly #loading = signal(false);
  readonly #error = signal<string | null>(null);

  // Public read-only state
  readonly users = this.#users.asReadonly();
  readonly filter = this.#filter.asReadonly();
  readonly search = this.#search.asReadonly();
  readonly selectedId = this.#selectedId.asReadonly();
  readonly loading = this.#loading.asReadonly();
  readonly error = this.#error.asReadonly();

  // Derived selectors (memoized, glitch-free)
  readonly filteredUsers = computed(() => {
    const filter = this.#filter();
    const term = this.#search().trim().toLowerCase();

    return this.#users().filter((user) => {
      const matchesStatus =
        filter === 'all' ||
        (filter === 'active' && user.active) ||
        (filter === 'inactive' && !user.active);

      const matchesSearch =
        !term ||
        user.name.toLowerCase().includes(term) ||
        user.email.toLowerCase().includes(term);

      return matchesStatus && matchesSearch;
    });
  });

  readonly selectedUser = computed(() => {
    const id = this.#selectedId();
    return id ? (this.#users().find((u) => u.id === id) ?? null) : null;
  });

  readonly activeCount = computed(
    () => this.#users().filter((u) => u.active).length
  );

  // Explicit state mutations
  setFilter(filter: UserFilter): void {
    this.#filter.set(filter);
  }

  setSearch(term: string): void {
    this.#search.set(term);
  }

  selectUser(id: string | null): void {
    this.#selectedId.set(id);
  }

  async load(): Promise<void> {
    this.#loading.set(true);
    this.#error.set(null);

    try {
      const users = await firstValueFrom(this.#http.get<User[]>('/api/users'));
      this.#users.set(users);
    } catch {
      this.#error.set('Failed to load users. Please try again.');
    } finally {
      this.#loading.set(false);
    }
  }

  async toggleActive(userId: string): Promise<void> {
    const target = this.#users().find((u) => u.id === userId);
    if (!target) return;

    const updated = { ...target, active: !target.active };

    // Optimistic update
    this.#users.update((list) =>
      list.map((u) => (u.id === userId ? updated : u))
    );

    try {
      await firstValueFrom(
        this.#http.patch<User>(`/api/users/${userId}`, { active: updated.active })
      );
    } catch {
      // Rollback on failure
      this.#users.update((list) =>
        list.map((u) => (u.id === userId ? target : u))
      );
      this.#error.set(`Could not update status for ${target.name}.`);
    }
  }
}
