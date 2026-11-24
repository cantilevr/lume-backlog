---
id: doc-26
title: Payments
type: specification
created_date: '2026-11-20T22:07:00Z'
updated_date: '2026-11-24T01:21:00Z'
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

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Cash at `lume-pos`, recorded on the tab | High | Low | Orders 1 |
| 2 | Card at `lume-pos`, with a card reader or Tap to Pay, into the restaurant's own Stripe account, connected in Backoffice | High | High | Orders 1 |
| 3 | Refunds at `lume-pos`, with a permission | High | Low | 2 |
| 4 | MB WAY at `lume-pos`: the guest approves the payment in the MB WAY app | High | Medium | 2 |
| 5 | Splitting the bill by person or by individual items | High | Medium | 1, Orders 4 |
| 6 | Offline: cash taken as usual, and card payments queued by the card reader | High | Medium | 1, 2, Orders 7 |
| 7 | Tips at `lume-pos`: the guest chooses a percentage or an amount, and the tip goes to whoever took the payment | Medium | Low | 2 |
| 8 | Paying at the table in `lume-guest`: card, Apple Pay, Google Pay or MB WAY, with a tip, which goes to whoever took the order | Medium | High | 2, Invoicing 8 |
| 9 | Splitting the bill on the guest's phone | Medium | Medium | 8 |
| 10 | Gift cards: a manager issues one at the counter, sent to the recipient by email, WhatsApp or SMS, and redeemed once against a bill | Low | Medium | 2 |
| 11 | Tip rules: when the guest also ordered on their own phone, the tip goes to the restaurant; a restaurant can pool every tip instead | Low | Medium | 7 |

Each legal entity's own Stripe account receives the payments of its venues. lume takes no fee; it earns only from its subscription. The guest's receipt is the invoice from Invoicing. Guests buy gift cards themselves in Restaurant apps (Restaurant apps 11).

## Not planned

Bank transfers; Multibanco references.
