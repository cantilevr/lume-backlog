---
id: doc-23
title: Orders
type: specification
created_date: '2026-11-20T21:46:00Z'
updated_date: '2026-11-24T00:09:00Z'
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

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Orders taken at `lume-pos`: lines with their options and notes, for a table; a tab per table that grows with each round | High | High | Menu 6, Team 3, Floor 1 |
| 2 | Every order sent to the kitchen at once, whoever placed it | High | Low | 1, Kitchen 1 |
| 3 | Changing or cancelling something already sent, with a permission | High | Medium | 1 |
| 4 | A tab split by person or by individual items | High | Medium | 1 |
| 5 | A tab moved to another table, or merged with another table's | Medium | Low | 1 |
| 6 | Past orders, in Backoffice | Medium | Low | 1 |
| 7 | Offline: orders taken as usual at `lume-pos` while the internet is down, printed for the kitchen on a printer on the restaurant's local network | High | High | 1 |
| 8 | Takeaway: the guest orders in `lume-guest`, gives their name and phone, chooses a pickup time, and gets a message when the order is ready | Medium | Medium | 1, Kitchen 2 |
| 9 | Undo: the last change to a tab undone, in `lume-pos`; once sent to the kitchen, only with the permission in 3 | Low | Low | 1 |
| 10 | Guests ordering at their table in `lume-guest`, from a QR code with a table | Medium | High | 1, Menu 7 |
| 11 | Orders taken in `lume-staff`, on waiters' phones | Medium | High | 1, Team 1 |

Orders also come in from Restaurant apps (Restaurant apps 7) and the delivery platforms (Delivery 1, 4, 10). Takeaway guests join the guest records through CRM (CRM 7).

## Not planned

Courses.
