// Calculates the FX markup charged on a cross-currency transaction, in integer paise.
const FX_MARKUP_BPS = 150; // 1.5%
const BPS_DENOMINATOR = 10_000;
const HALF_UP = BPS_DENOMINATOR / 2;

/**
 * Returns the FX markup in paise for the given amount in paise.
 * Integer arithmetic only: exactly half a paisa rounds up (1100 → 16.5 → 17).
 */
export function applyFxMarkup(amountPaise: number): number {
  if (!Number.isFinite(amountPaise) || !Number.isInteger(amountPaise) || amountPaise < 0) {
    throw new Error('INVALID_AMOUNT');
  }
  return Math.floor((amountPaise * FX_MARKUP_BPS + HALF_UP) / BPS_DENOMINATOR);
}
