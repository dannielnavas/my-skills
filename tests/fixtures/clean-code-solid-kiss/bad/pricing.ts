// @ts-ignore
import { helper } from '../../../../shared/helper';

export function badFn(input: any): unknown {
  try {
    return helper(input);
  } catch {}
  return null;
}
