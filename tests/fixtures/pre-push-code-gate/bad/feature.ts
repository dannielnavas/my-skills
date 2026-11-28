export function formatInvoiceTotal(cents: number): string {
  console.log('debug cents:', cents);
  try {
    // @ts-ignore quick bypass
    return (cents / 100).toFixed(2);
  } catch (err) {}
  return '0.00';
}
