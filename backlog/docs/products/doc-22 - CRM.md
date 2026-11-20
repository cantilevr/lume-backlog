---
id: doc-22
title: CRM
type: specification
created_date: '2026-11-20T21:28:00Z'
updated_date: '2026-11-20T21:28:00Z'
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

- Guest records, built from bookings, the waiting list and, later, orders.
- A guest's history shown to staff when they arrive.
- Consent to marketing, asked when a guest books or joins the waiting list, and recorded.
- Campaigns by SMS and WhatsApp, to guests who consented.
- A review request after a visit, to guests who consented.
- Reviews from Google (and TheFork, with partner access) in one place, with the rating over time, and
  replies drafted by an agent for the manager to approve.
- Loyalty, with rules the restaurant sets, for guests with accounts. Accounts come with Restaurant apps.

## Not planned

Staff notes on a guest; matching reviews to guest records.
