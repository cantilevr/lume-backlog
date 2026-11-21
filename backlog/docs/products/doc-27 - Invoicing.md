---
id: doc-27
title: Invoicing
type: specification
created_date: '2026-11-20T23:09:00Z'
updated_date: '2026-11-21T01:42:00Z'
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
| Invoicing's module in Backoffice | Invoices; the SAF-T export; the accountant's email; connecting the owner's SAFE signing account |
| `lume-guest` | The guest gives their NIF when paying |
| `lume-pos` | The guest's NIF at the counter; credit notes on refunds |

## Capabilities

- A simplified invoice for every payment, or an invoice with the guest's NIF when they ask for one,
  given when paying.
- Credit notes, for refunds.
- Invoices issued on paper during an outage, recovered from what `lume-pos` recorded, with nothing
  typed in again. When a restaurant skipped the paper invoice, lume issues the invoice once the
  connection returns.
- The invoice reaches the guest as a link by email when lume has their email, otherwise by WhatsApp,
  otherwise by SMS, otherwise printed.
- Every invoice reported to the AT, as the law requires.
- The SAF-T, exported each month in Backoffice and emailed to the accountant on the first of the month.
- Invoices issued by lume's own invoicing software, certified by the AT.
- PDF invoices sent electronically carry a qualified signature through SAFE, the state's invoice-signing
  service: the owner creates a signing account for the restaurant with their Chave Movel Digital or
  Citizen Card, and lume reminds them to renew it before it expires, at most every 45 days. SAFE covers
  companies and cooperatives; a restaurant run by a sole trader gets its invoices printed by default.
