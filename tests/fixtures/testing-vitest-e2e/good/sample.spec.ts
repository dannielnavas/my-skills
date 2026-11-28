// Good fixture: avoids waitForTimeout(1000), cy.wait(2000), and test.only()
import { describe, expect, it } from 'vitest';

describe('good suite', () => {
  it('verifies deterministic assertion', () => {
    expect(1 + 1).toBe(2);
  });
});
