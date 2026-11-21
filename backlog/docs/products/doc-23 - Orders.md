---
id: doc-23
title: Orders
type: specification
created_date: '2026-11-20T21:46:00Z'
updated_date: '2026-11-21T01:26:00Z'
---
Orders taken by staff, and by guests at their table or for takeaway, sent straight to the kitchen.

## Who uses it

| Who | Uses Orders to |
|---|---|
| Staff | Take orders, manage each table's tab |
| Guests | Order at their table or for takeaway |
| Owner or manager | See past orders, set up takeaway |

## Where it's used

| Where | What happens there |
|---|---|
| Orders' module in Backoffice | Past orders; settings such as takeaway |
| `lume-pos` | Staff take orders and manage tabs, on a shared tablet at the counter |
| `lume-staff` | Staff take orders, on their phone |
| `lume-guest` | Guests order at their table or for takeaway |
| Delivery platforms | Orders placed there come in, once the restaurant has Delivery |

## What an order holds

Its lines (a dish, a quantity, the options picked, a note), the table or, for takeaway, the pickup time
and the guest's name and phone, and who placed it.

## Capabilities

- Orders from `lume-pos`, `lume-staff`, `lume-guest`, Restaurant apps and, with Delivery, the delivery
  platforms.
- Every order sent to the kitchen at once, whoever placed it.
- A tab per table that grows with each round. It can be moved to another table, merged with another
  table's, and split by person or by individual items.
- Changing or cancelling something already sent needs a permission.
- Takeaway: the guest gives their name and phone, chooses a pickup time, and gets a message when the
  order is ready. The guest joins the restaurant's guest records, for CRM.
- Past orders, in Backoffice.

## Not planned

Courses.
