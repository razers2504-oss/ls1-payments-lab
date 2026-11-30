// Calculates the FX markup charged on a cross-currency transaction.
const FX_MARKUP_RATE = 0.015; // 1.5%
const PAISE_PER_RUPEE = 100;

/**
 * Returns the FX markup in paise for the given amount.
 * The amount is converted to rupees, the markup rate applied, and the result rounded to the nearest paisa.
 */
export function applyFxMarkup(amountPaise: number): number {
  if (!Number.isFinite(amountPaise) || !Number.isInteger(amountPaise) || amountPaise < 0) {
    throw new Error('INVALID_AMOUNT');
  }
  const amountRupees = amountPaise / PAISE_PER_RUPEE;
  const markupRupees = amountRupees * FX_MARKUP_RATE;
  return Math.round(markupRupees * PAISE_PER_RUPEE);
}
