// Reference Example: Pragmatic SOLID + KISS in TypeScript
// - SRP: Pricing calculation isolated from HTTP/DB concerns
// - OCP: New discount rules added via strategy map without editing calculator flow
// - KISS: Plain typed functions instead of heavy class hierarchies

export interface PriceInput {
  readonly subtotalCents: number;
  readonly discountType: 'none' | 'percentage' | 'fixed';
  readonly discountValue: number;
}

export type DiscountStrategy = (subtotalCents: number, value: number) => number;

const DISCOUNT_STRATEGIES: Readonly<Record<PriceInput['discountType'], DiscountStrategy>> = {
  none: () => 0,
  percentage: (subtotal, percent) => Math.round((subtotal * Math.min(percent, 100)) / 100),
  fixed: (subtotal, amountCents) => Math.min(subtotal, Math.max(amountCents, 0)),
};

export function calculateFinalTotalCents(input: PriceInput): number {
  if (input.subtotalCents <= 0) {
    return 0;
  }

  const strategy = DISCOUNT_STRATEGIES[input.discountType];
  const discountCents = strategy(input.subtotalCents, input.discountValue);

  return Math.max(input.subtotalCents - discountCents, 0);
}
