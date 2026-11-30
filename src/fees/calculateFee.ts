// Calculates the processing fee for a transaction, based on the merchant's pricing tier.
import { FeeError, type Tier } from './FeeError.js';

export type { Tier } from './FeeError.js';
export { FeeError } from './FeeError.js';

interface TierPricing {
  /** Percentage rate as a decimal, e.g. 0.029 for 2.9%. */
  rate: number;
  /** Minimum fee in paise (0 means no minimum). */
  minimumFeePaise: number;
}

const PRICING: Record<Tier, TierPricing> = {
  STARTER: { rate: 0.029, minimumFeePaise: 300 },
  GROWTH: { rate: 0.0175, minimumFeePaise: 0 },
  ENTERPRISE: { rate: 0.0025, minimumFeePaise: 0 },
};

const PAISE_PER_RUPEE = 100;

function assertValidAmount(amountPaise: number): void {
  if (!Number.isFinite(amountPaise) || !Number.isInteger(amountPaise) || amountPaise < 0) {
    throw new FeeError('INVALID_AMOUNT');
  }
}

/**
 * Returns the fee in paise for the given amount and tier.
 * Rounds to the nearest paisa and applies the tier's minimum fee.
 */
export function calculateFee(amountPaise: number, tier: Tier): number {
  assertValidAmount(amountPaise);
  if (amountPaise === 0) return 0;

  const { rate, minimumFeePaise } = PRICING[tier];
  const amountRupees = amountPaise / PAISE_PER_RUPEE;
  const feePaise = Math.round(amountRupees * rate * PAISE_PER_RUPEE);

  return Math.max(feePaise, minimumFeePaise);
}
