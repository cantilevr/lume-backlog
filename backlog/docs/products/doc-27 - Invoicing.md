---
id: doc-27
title: Invoicing
type: specification
created_date: '2026-11-20T23:09:00Z'
updated_date: '2026-11-24T01:21:00Z'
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

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | A simplified invoice for every payment, or an invoice with the guest's NIF when they ask for one, given when paying and printed at `lume-pos`. Invoices are issued by lume's own invoicing software, certified by the AT | High | High | Payments 1 |
| 2 | The SAF-T, exported each month in Backoffice | High | Medium | 1 |
| 3 | Every invoice reported to the AT, as the law requires | High | Medium | 1 |
| 4 | Credit notes, for refunds, issued at `lume-pos` | High | Medium | 1, Payments 3 |
| 5 | Offline: invoices issued on paper during an outage, recovered from what `lume-pos` recorded, with nothing typed in again. When a restaurant skipped the paper invoice, lume issues the invoice once the connection returns | High | Medium | 1, Payments 6 |
| 6 | The SAF-T emailed to the accountant on the first of the month | Medium | Low | 2 |
| 7 | SAFE signing: PDF invoices sent electronically carry a qualified signature through SAFE, the state's invoice-signing service. The owner creates a signing account for the restaurant with their Chave Movel Digital or Citizen Card, and lume reminds them to renew it before it expires, at most every 45 days. SAFE covers companies and cooperatives | Medium | High | 1 |
| 8 | The invoice reaches the guest as a link by email when lume has their email, otherwise by WhatsApp, otherwise by SMS. A restaurant run by a sole trader gets its invoices printed | Medium | Medium | 7 |
| 9 | The guest gives their NIF in `lume-guest` when paying | Medium | Low | 8, Payments 8 |

Delivery orders are invoiced too (Delivery 2).
A venue invoices under the NIF of the legal entity it belongs to, which holds its SAFE signing account, its AT
credentials and its own SAF-T.
