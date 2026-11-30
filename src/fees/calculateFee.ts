// Calculates the processing fee for a transaction, based on the merchant's pricing tier.
import { FeeError, type Tier } from './FeeError.js';

export type { Tier } from './FeeError.js';
export { FeeError } from './FeeError.js';

interface TierPricing {
  /** Rate in basis points: 290 bps = 2.9%. */
  bps: number;
  /** Minimum fee in paise (0 means no minimum). */
  minimumFeePaise: number;
}

const PRICING: Record<Tier, TierPricing> = {
  STARTER: { bps: 290, minimumFeePaise: 300 },
  GROWTH: { bps: 175, minimumFeePaise: 0 },
  ENTERPRISE: { bps: 25, minimumFeePaise: 0 },
};

const BPS_DENOMINATOR = 10_000;
const HALF_UP = BPS_DENOMINATOR / 2;

function assertValidAmount(amountPaise: number): void {
  if (!Number.isFinite(amountPaise) || !Number.isInteger(amountPaise) || amountPaise < 0) {
    throw new FeeError('INVALID_AMOUNT');
  }
}

/**
 * Returns the fee in paise for the given amount and tier.
 * Integer arithmetic only: rounds half-up to the nearest paisa (5800 at 25 bps → 14.5 → 15),
 * then applies the tier's minimum fee. Zero is always free.
 */
export function calculateFee(amountPaise: number, tier: Tier): number {
  assertValidAmount(amountPaise);
  if (amountPaise === 0) return 0;

  const { bps, minimumFeePaise } = PRICING[tier];
  const feePaise = Math.floor((amountPaise * bps + HALF_UP) / BPS_DENOMINATOR);

  return Math.max(feePaise, minimumFeePaise);
}
