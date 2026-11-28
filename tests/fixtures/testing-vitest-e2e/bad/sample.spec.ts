import { describe, it } from 'vitest';

describe('bad suite', () => {
  it.only('uses arbitrary sleep', async () => {
    await page.waitForTimeout(3000);
  });
});
