---
id: doc-27
title: Invoicing
type: specification
created_date: '2026-11-20T23:09:00Z'
updated_date: '2026-11-20T23:09:00Z'
---
The legal invoice for every payment, issued as Portuguese law requires, and the records the restaurant
and its accountant need.

## Who uses it

| Who | Uses Invoicing to |
|---|---|
| Guests | Get their invoice, with their NIF if they ask |
| Staff | Take the guest's NIF at the counter; issue credit notes on refunds |
| Owner or manager | See invoices, export the SAF-T, set the accountant's email |

## Where it's used

| Where | What happens there |
|---|---|
| Invoicing's module in Backoffice | Invoices; the SAF-T export; the accountant's email |
| `lume-guest` | The guest gives their NIF when paying |
| `lume-pos` | The guest's NIF at the counter; credit notes on refunds |

## Capabilities

- A simplified invoice for every payment, or an invoice with the guest's NIF when they ask for one,
  given when paying.
- Credit notes, for refunds.
- The invoice reaches the guest as a link by email when lume has their email, otherwise by WhatsApp,
  otherwise by SMS, otherwise printed.
- Every invoice reported to the AT, as the law requires.
- The SAF-T, exported each month in Backoffice and emailed to the accountant on the first of the month.
- Invoices issued first through a certified provider's API, then by lume's own certified
  implementation, built and certified while Orders and Payments are in use. The provider can be swapped
  for lume's own implementation without changing the products around it.
