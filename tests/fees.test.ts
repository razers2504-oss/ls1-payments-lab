// Existing tests written by the team. Do they cover the risky cases?
import { describe, expect, it } from 'vitest';
import { calculateFee, FeeError } from '../src/fees/calculateFee.js';

describe('calculateFee', () => {
  it('STARTER: ₹1,000.00 → ₹29.00', () => {
    expect(calculateFee(100_000, 'STARTER')).toBe(2_900);
  });
  it('STARTER: ₹10,000.00 → ₹290.00', () => {
    expect(calculateFee(1_000_000, 'STARTER')).toBe(29_000);
  });
  it('STARTER: ₹100.00 hits the ₹3.00 minimum fee', () => {
    expect(calculateFee(10_000, 'STARTER')).toBe(300);
  });
  it('GROWTH: ₹1,000.00 → ₹17.50', () => {
    expect(calculateFee(100_000, 'GROWTH')).toBe(1_750);
  });
  it('GROWTH: ₹10,000.00 → ₹175.00', () => {
    expect(calculateFee(1_000_000, 'GROWTH')).toBe(17_500);
  });
  it('ENTERPRISE: ₹1,000.00 → ₹2.50', () => {
    expect(calculateFee(100_000, 'ENTERPRISE')).toBe(250);
  });
  it('ENTERPRISE: ₹10,000.00 → ₹25.00', () => {
    expect(calculateFee(1_000_000, 'ENTERPRISE')).toBe(2_500);
  });
  it('rejects a negative amount', () => {
    expect(() => calculateFee(-100, 'GROWTH')).toThrow(FeeError);
  });

  // Added in review (T-001): the risky cases the original tests missed.
  it.each([
    [5_800, 15],
    [41_000, 103],
    [87_800, 220],
  ])('ENTERPRISE half-paisa: %i → %i paise (x.5 rounds up)', (amount, expected) => {
    expect(calculateFee(amount, 'ENTERPRISE')).toBe(expected);
  });
  it.each([
    [10_327, 300],
    [10_328, 300],
    [10_363, 301],
  ])('STARTER minimum-fee boundary: %i → %i paise', (amount, expected) => {
    expect(calculateFee(amount, 'STARTER')).toBe(expected);
  });
  it.each(['STARTER', 'GROWTH', 'ENTERPRISE'] as const)('%s: zero amount → zero fee', (tier) => {
    expect(calculateFee(0, tier)).toBe(0);
  });
  it.each([100.5, Number.NaN, Number.POSITIVE_INFINITY])('rejects invalid amount %s', (amount) => {
    expect(() => calculateFee(amount, 'ENTERPRISE')).toThrow(FeeError);
  });
});
