---
id: doc-26
title: Payments
type: specification
created_date: '2026-11-20T22:07:00Z'
updated_date: '2026-11-20T22:07:00Z'
---
How guests pay their bill: at the table on their phone, or at the counter. The money goes straight to
the restaurant.

## Who uses it

| Who | Uses Payments to |
|---|---|
| Guests | Pay their bill, split it, tip |
| Staff | Take payment at the counter, refund, sell gift cards |
| Owner or manager | Connect the restaurant's Stripe account, choose how tips are shared |

## Where it's used

| Where | What happens there |
|---|---|
| Payments' module in Backoffice | The restaurant's Stripe account; tip settings |
| `lume-guest` | Guests pay at the table: split the bill, tip |
| `lume-pos` | Payment at the counter, refunds, gift cards |

## Capabilities

- Payment methods: card, Apple Pay, Google Pay, MB WAY and cash. Cash is recorded at the counter.
- Splitting: by person, or by individual items (Orders).
- Tips: the guest chooses a percentage or an amount. A tip goes to whoever took the payment; when the
  guest paid on their own phone, to whoever took the order; when the guest also ordered on their own
  phone, to the restaurant. A restaurant can pool every tip instead.
- Refunds, at `lume-pos`, with a permission.
- Gift cards: a manager issues one at the counter, sent to the recipient by email, WhatsApp or SMS, and
  redeemed once against a bill. Guests will buy them themselves later, in Restaurant apps.
- Money: each restaurant's own Stripe account receives its payments. lume takes no fee; it earns only
  from its subscription.
- Receipts: the invoice from Invoicing is the guest's receipt.

## Not planned

Bank transfers; Multibanco references.
