export function formatInvoiceTotal(cents: number): string {
  if (!Number.isFinite(cents)) {
    throw new Error('Invalid invoice amount');
  }
  return (cents / 100).toFixed(2);
}
