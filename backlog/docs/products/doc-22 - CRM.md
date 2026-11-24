---
id: doc-22
title: CRM
type: specification
created_date: '2026-11-20T21:28:00Z'
updated_date: '2026-11-24T02:09:00Z'
---
What a restaurant knows about its guests, and how it stays in touch with them.

## Who uses it

```mermaid
usecase-beta
direction LR
actor owner("Owner or manager")
actor staff("Room manager and staff")
actor guest("Guests")
actor google("Google")
actor thefork("TheFork")
systemBoundary crm["CRM"]
  uc1("1 See guest records from bookings")
  uc2("2 Give consent to marketing")
  uc3("3 See a guest's history at arrival")
  uc4("4 Run campaigns")
  uc5("5 See guest records from the waiting list")
  uc6("6 Get a review request after a visit")
  uc7("7 See guest records from orders")
  uc8("8 Follow Google reviews")
  uc9("9 Approve replies drafted by an agent")
  uc10("10 See a guest's history on a phone")
  uc11("11 Follow TheFork reviews")
  uc12("12 Set loyalty rules, collect loyalty")
end
owner --> uc1
guest --> uc2
staff --> uc3
owner --> uc4
guest --> uc4
owner --> uc5
guest --> uc6
owner --> uc7
owner --> uc8
google --> uc8
owner --> uc9
staff --> uc10
owner --> uc11
thefork --> uc11
owner --> uc12
guest --> uc12
```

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
