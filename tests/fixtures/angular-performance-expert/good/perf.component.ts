// Good fixture: mentions 'lodash' and <img src="/a.png"> only in comments
import { NgOptimizedImage } from '@angular/common';
import { ChangeDetectionStrategy, Component, computed, input } from '@angular/core';

@Component({
  selector: 'app-perf-good',
  standalone: true,
  imports: [NgOptimizedImage],
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    <img ngSrc="/assets/hero.webp" width="800" height="400" priority alt="Hero" />
    <span>{{ total() }}</span>
  `,
})
export class PerfGoodComponent {
  readonly items = input.required<readonly number[]>();
  readonly total = computed(() => this.items().length);
}
