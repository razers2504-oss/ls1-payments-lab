<!-- Context file for AI assistants working in this repo: rules, commands and the definition of done. -->
# CLAUDE.md: ls1-payments-lab

A tiny payments service: fee calculation (`src/fees`), FX markup (`src/fx`) and a ledger consumer (`src/ledger`). It has no database and no server.

## Stack and commands
- Node 22, TypeScript (`nodenext`: relative imports end in `.js`), Vitest, ESLint flat config.
- `npm run check`: tests + lint + typecheck. Must pass after every change.
- `npm run reconcile`: runs finance's samples in `fixtures/`. Must print `2000 / 2000` and `500 / 500`.
- `npm run boundaries`: the import rule below.
- `npm run merge-check`: the merge gate (all of the above + a decision log).

## Money rules
- All amounts, fees and markups are **integer paise**. Never convert to rupees, never `/ 100`, never decimal rates such as `0.015` or `0.0025`.
- Round **half-up to the nearest paisa** in integer arithmetic: `Math.floor((amountPaise * bps + 5000) / 10000)`. Never `Math.round` on a float.
- Exactly half a paisa rounds **up** (16.5 → 17).

## Fees (`calculateFee`, see docs/fees-spec.md)
- STARTER 290 bps with a minimum fee of 300 paise; GROWTH 175 bps; ENTERPRISE 25 bps.
- Round first, then apply the minimum. Zero amount → 0 (no minimum on zero).
- Negative, non-integer or non-finite amount → `FeeError('INVALID_AMOUNT')`.

## FX (`applyFxMarkup`)
- 150 bps (1.5%), rounded half-up as above. Zero → 0. Invalid amount → throws `INVALID_AMOUNT`.

## Edge cases that must stay exact
- Half-paisa amounts: FX at ₹11.00 / ₹15.00 / ₹19.00 (1100 → 17, 1500 → 23, 1900 → 29); ENTERPRISE at ₹58.00 (5800 → 15).
- The STARTER minimum boundary: 10327 → 300 (minimum), 10363 → 301.
- Large amounts (₹1 lakh and more), with no float drift.

## Never
- Never change the signatures `calculateFee(amountPaise: number, tier: Tier): number` or `applyFxMarkup(amountPaise: number): number`.
- `src/fees` and `src/fx` must never import from `src/ledger`. Only the ledger depends on fees.
- Never change an expected value in an existing test or in `fixtures/` to make something pass. Never regenerate the fixtures.
- Never `git push`, and never read `.env` files.

## Definition of done
1. `npm run check` passes, and every new behaviour or edge case has a test.
2. `npm run reconcile` shows every row matching.
3. `npm run boundaries` passes.
4. A decision log `docs/decisions/DL-00X.md` is written from the template, with Residual risk and Approved by filled in. `npm run merge-check` prints `READY TO MERGE`.
5. You list what you changed and anything you were unsure about.
