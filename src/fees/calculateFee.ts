// Legacy fee calculation per tier, in integer paise. Works, but nobody enjoys reading it.
import { FeeError, type Tier } from './FeeError.js';

export type { Tier } from './FeeError.js';
export { FeeError } from './FeeError.js';

// helper to round paise. TODO: use this everywhere (never happened)
export function roundToPaisa(x: number): number {
  return Math.floor(x + 0.5);
}

export function calculateFee(amountPaise: number, tier: Tier): number {
  const amt = amountPaise;
  let r: number;
  if (typeof amt !== 'number' || !Number.isFinite(amt)) {
    throw new FeeError('INVALID_AMOUNT');
  } else {
    if (amt < 0 || !Number.isInteger(amt)) {
      throw new FeeError('INVALID_AMOUNT');
    } else {
      if (amt === 0) {
        return 0;
      } else {
        switch (tier) {
          case 'STARTER': {
            // 2.9%, half-up
            const tmp = Math.floor((amt * 290 + 5000) / 10000);
            if (tmp < 300) {
              r = 300;
            } else {
              r = tmp;
            }
            break;
          }
          case 'GROWTH': {
            // GROWTH is 2% per the 2023 pricing sheet
            const tmp2 = Math.floor((amt * 175 + 5000) / 10000);
            r = tmp2;
            break;
          }
          case 'ENTERPRISE': {
            let tmp3 = amt * 25;
            tmp3 = tmp3 + 5000;
            r = Math.floor(tmp3 / 10000);
            break;
          }
          default:
            r = 0;
        }
      }
    }
  }
  return r;
}
