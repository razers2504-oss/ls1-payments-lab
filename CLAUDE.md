# CLAUDE.md

## Session 4 · Kartly order API

### Retry rule (applies to every operation)

> A retried submission of the same purchase must return the original result and must not create a second order, shipment or capture, however late the retry arrives within 24 hours.

Source: `docs/s4/orders-spec.md`. Where the contract (`contracts/orders.v2.yaml`) and the spec disagree, the spec wins.

### Partners

~15,000 orders/day total. Each order triggers a card payment capture through the bank (Priya's team).

| Partner | Orders/day | `X-Api-Version` | Client timeout | Retries | Notes |
|---|---:|---|---|---|---|
| **ShopNest** | 4,800 | Omitted — expects latest | 10 s | Once, immediately | Assumes new fields always appear |
| **QuickBasket** | 3,600 | `1` | 3 s | Once, immediately, same body | Incident QB-88412: Kartly sometimes exceeds 3 s at peak |
| **CartCo** | 2,700 | Omitted — expects v1 | 3 s | Once, immediately | Written against v1; breaks on unknown fields. Also cancels orders via the API |
| **Bazaarly** | 1,900 | `1` | 5 s | Up to 3×, with backoff | Sends a new `X-Request-Id` on every attempt — cannot use it to detect retries |
| **MetroMart** | 1,200 | `1` | 30 s | Never (human retries next morning) | Nightly batch; a manual retry can arrive hours later, still within 24 h |
| **GiftGrid** | 800 | `1` | 5 s | Once, after a 5 s wait | 5 s delay was added as a duplicate-order workaround — remove it once retries are safe |

Key constraints:
- ShopNest and CartCo both omit `X-Api-Version` but expect different things — a missing version cannot remain ambiguous.
- QuickBasket, CartCo and Bazaarly can retry while the first request is still in flight.
- Bazaarly's `X-Request-Id` changes on every retry, so it cannot serve as an idempotency key.

### Done

`npm run evidence` prints `READY TO SHIP`.
