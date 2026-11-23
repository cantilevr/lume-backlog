---
id: doc-22
title: CRM
type: specification
created_date: '2026-11-20T21:28:00Z'
updated_date: '2026-11-23T16:39:00Z'
---
What a restaurant knows about its guests, and how it stays in touch with them.

## Who uses it

| Who | Uses CRM to |
|---|---|
| Owner or manager | See guests and their history, run campaigns, follow reviews, set loyalty rules |
| Room manager and staff | See a guest's history when they arrive |

## Where it's used

| Where | What happens there |
|---|---|
| CRM's module in Backoffice | Guests, campaigns, reviews, loyalty rules |
| `lume-floor`, `lume-staff` | A guest's history, when they arrive |
| Restaurant apps | Loyalty, for guests with accounts |

## What a guest record holds

One record per guest per restaurant, matched by phone number. It holds the guest's visits (seated
bookings and walk-ins), visit count, last visit, average spend (once the restaurant has Orders),
allergies, and their consent to marketing.

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Guest records built from bookings, matched by phone number | High | Medium | Reservations 1 |
| 2 | Consent to marketing, asked when a guest books or joins the waiting list, and recorded | High | Low | 1 |
| 3 | A guest's history shown to staff when they arrive, in `lume-floor` | High | Medium | 1 |
| 4 | Campaigns by SMS and WhatsApp, to guests who consented | High | Medium | 2 |
| 5 | Guest records from the waiting list | Medium | Low | 1, Floor 3 |
| 6 | A review request after a visit, to guests who consented | Medium | Low | 2 |
| 7 | Guest records from orders: the average spend, and takeaway guests | Medium | Medium | 1, Orders 1 |
| 8 | Reviews from Google in one place, with the rating over time | Medium | Medium | - |
| 9 | Replies to reviews drafted by an agent, for the manager to approve | Medium | Medium | 8 |
| 10 | A guest's history in `lume-staff` | Low | Low | 3, Team 1 |
| 11 | Reviews from TheFork, with partner access | Low | Medium | 8, Reservations 4 |
| 12 | Loyalty, with rules the restaurant sets, for guests with accounts. Accounts come with Restaurant apps | High | Medium | Restaurant apps 2 |

## Not planned

Staff notes on a guest; matching reviews to guest records.
