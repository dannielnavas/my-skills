import _ from 'lodash';
import { Component } from '@angular/core';

@Component({
  selector: 'app-perf-bad',
  template: `
    <img src="/assets/hero.png" alt="Hero" />
    <span>{{ items.filter(isActive).length }}</span>
  `,
})
export class PerfBadComponent {
  items = [1, 2, 3];
  isActive = (n: number) => _.isNumber(n);
}
