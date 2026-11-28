import { Component, Input } from '@angular/core';
import { BehaviorSubject } from 'rxjs';

@Component({
  selector: 'app-bad',
  template: `<div *ngIf="name">{{ name }}</div>`,
})
export class BadComponent {
  @Input() name = '';
  state$ = new BehaviorSubject<string>('');
}
