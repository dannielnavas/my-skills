export const badCors = {
  origin: '*',
  credentials: true,
};

export function runUnsafe(code: string): unknown {
  return eval(code);
}
