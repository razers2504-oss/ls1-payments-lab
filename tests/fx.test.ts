// Existing tests written by the team. Do they cover the risky cases?
import { describe, expect, it } from 'vitest';
import { applyFxMarkup } from '../src/fx/applyFxMarkup.js';

describe('applyFxMarkup', () => {
  it('₹100.00 → ₹1.50', () => {
    expect(applyFxMarkup(10_000)).toBe(150);
  });
  it('₹1,000.00 → ₹15.00', () => {
    expect(applyFxMarkup(100_000)).toBe(1_500);
  });
  it('₹10,000.00 → ₹150.00', () => {
    expect(applyFxMarkup(1_000_000)).toBe(15_000);
  });
  it('zero → zero', () => {
    expect(applyFxMarkup(0)).toBe(0);
  });
  // Half-paisa amounts: 1.5% lands on exactly x.5 paise and must round half-up.
  it('₹11.00 → 16.5 paise rounds up to 17', () => {
    expect(applyFxMarkup(1_100)).toBe(17);
  });
  it.each([
    [1_500, 23],
    [1_900, 29],
    [6_700, 101],
    [8_543_500, 128_153],
  ])('half-paisa amount %i → %i paise', (amount, expected) => {
    expect(applyFxMarkup(amount)).toBe(expected);
  });
  it.each([-100, 100.5, Number.NaN, Number.POSITIVE_INFINITY])('rejects invalid amount %s', (amount) => {
    expect(() => applyFxMarkup(amount)).toThrow('INVALID_AMOUNT');
  });
});
