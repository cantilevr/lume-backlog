---
id: doc-38
title: POS release
type: specification
created_date: '2026-11-23T23:52:00Z'
updated_date: '2026-11-24T12:37:00Z'
---
The deliverables of the POS release, in order. Each deliverable is one milestone, named after it
("POS: Kitchen screen"). The numbers are capabilities in the product and app docs named before them.

Invoicing comes first, with the smallest sale it can invoice, so the AT's review of at least 30 days
runs while the rest is built; it is submitted once the SAF-T works.

| # | Deliverable | Brings | Status |
|---|---|---|---|
| 1 | Counter orders | **Orders:** 1 orders taken at `lume-pos`, a tab per table. **lume-pos:** deployed on the shared tablet | Planned |
| 2 | Cash and invoices | **Payments:** 1 cash, recorded on the tab. **Invoicing:** 1 the certified invoice for every payment, printed at `lume-pos` | Planned |
| 3 | SAF-T | **Invoicing:** 2 the SAF-T, exported each month in Backoffice | Planned |
| 4 | Reported to the AT | **Invoicing:** 3 every invoice reported to the AT | Planned |
| 5 | Kitchen screen | **Orders:** 2 every order sent to the kitchen at once. **Kitchen:** 1 a station screen in `lume-kitchen`. **lume-kitchen:** deployed | Planned |
| 6 | Order states | **Kitchen:** 2 new, in preparation, ready | Planned |
| 7 | Card | **Payments:** 2 card at `lume-pos`, with a card reader or Tap to Pay, into the restaurant's own Stripe account | Planned |
| 8 | Refunds | **Payments:** 3 refunds, with a permission. **Invoicing:** 4 credit notes | Planned |
| 9 | Changes and cancellations | **Orders:** 3 changing or cancelling something already sent, with a permission | Planned |
| 10 | Stations | **Kitchen:** 3 several stations, each dish sent to one | Planned |
| 11 | Printed tickets | **Kitchen:** 4 printed tickets | Planned |
| 12 | MB WAY | **Payments:** 4 MB WAY at `lume-pos` | Planned |
| 13 | Split bill | **Orders:** 4 a tab split by person or by item. **Payments:** 5 splitting the bill | Planned |
| 14 | Offline | **Orders:** 7 orders taken offline, printed for the kitchen on the local network. **Payments:** 6 cash, and card payments queued by the reader. **Invoicing:** 5 paper invoices recovered | Planned |
| 15 | Move and merge tabs | **Orders:** 5 a tab moved to another table, or merged with another's | Planned |
| 16 | Past orders | **Orders:** 6 past orders, in Backoffice | Planned |
| 17 | Ready alert at the counter | **Kitchen:** 5 an alert at `lume-pos` when an order is ready | Planned |
| 18 | Tips | **Payments:** 7 tips at `lume-pos` | Planned |
| 19 | SAF-T to the accountant | **Invoicing:** 6 the SAF-T emailed to the accountant each month | Planned |
| 20 | Clocking at the counter | **Team:** 8 clocking in and out by signing in to and out of `lume-pos` | Planned |
| 21 | Ordered and Paying states | **Floor:** 9 the Ordered and Paying states, set automatically | Planned |
| 22 | Ready alert on a phone | **Kitchen:** 6 the waiter hears in `lume-staff` when an order is ready. **Infrastructure:** push notifications to `lume-staff` | Planned |
| 23 | Takeaway | **Orders:** 8 takeaway ordered in `lume-guest` | Planned |
| 24 | Guests from orders | **CRM:** 7 guest records from orders: the average spend, and takeaway guests | Planned |
| 25 | Invoice by link | **Invoicing:** 7 SAFE signing, 8 the invoice sent to the guest as a link | Planned |
| 26 | Ordering at the table | **Menu:** 7 QR codes with a table. **Orders:** 10 guests ordering at their table in `lume-guest` | Planned |
| 27 | Paying at the table | **Payments:** 8 paying at the table in `lume-guest`. **Invoicing:** 9 the guest's NIF in `lume-guest` | Planned |
| 28 | Split on the phone | **Payments:** 9 splitting the bill on the guest's phone | Planned |
| 29 | Orders on a phone | **Orders:** 11 orders taken in `lume-staff` | Planned |

## Later

Low-value deliverables, in the order customers ask for them.

| Deliverable | Brings |
|---|---|
| Gift cards | **Payments:** 10 gift cards issued at the counter |
| Tip rules | **Payments:** 11 tip rules |
