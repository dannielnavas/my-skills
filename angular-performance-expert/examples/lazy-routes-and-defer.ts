// Reference Example: Lazy Routes, @defer, NgOptimizedImage, and Memoized computed()
import { NgOptimizedImage } from '@angular/common';
import { ChangeDetectionStrategy, Component, computed, input } from '@angular/core';
import { Routes } from '@angular/router';

export const DASHBOARD_ROUTES: Routes = [
  {
    path: 'analytics',
    loadComponent: () =>
      import('./analytics-panel.component').then((m) => m.AnalyticsPanelComponent),
  },
];

@Component({
  selector: 'app-dashboard-hero',
  standalone: true,
  imports: [NgOptimizedImage],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <section class="hero">
      <img
        ngSrc="/assets/hero.webp"
        width="1200"
        height="480"
        priority
        alt="Analytics dashboard banner"
      />
      <p class="hero__summary">Active items: {{ activeCount() }}</p>

      @defer (on viewport) {
        <app-heavy-chart [items]="items()" />
      } @placeholder (minimum 150ms) {
        <div class="hero__chart-skeleton" style="min-height: 320px"></div>
      }
    </section>
  `,
})
export class DashboardHeroComponent {
  readonly items = input.required<readonly { readonly id: string; readonly active: boolean }[]>();

  readonly activeCount = computed(
    () => this.items().filter((item) => item.active).length,
  );
}
