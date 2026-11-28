// Good fixture: mentions @Input(), *ngIf, BehaviorSubject, .subscribe() only in comments
import { ChangeDetectionStrategy, Component, input } from '@angular/core';

@Component({
  selector: 'app-good',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `@if (title()) { <h1 class="card__title">{{ title() }}</h1> }`,
})
export class GoodComponent {
  readonly title = input.required<string>();
}
