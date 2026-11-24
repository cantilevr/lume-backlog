---
id: doc-30
title: Analytics
type: specification
created_date: '2026-11-21T01:20:00Z'
updated_date: '2026-11-24T02:09:00Z'
---
What the restaurant learns from everything lume sees: what it sells, how its room and its bookings
work, what things cost, who comes back, and what guests want.

## Who uses it

```mermaid
usecase-beta
direction LR
actor owner("Owner")
actor manager("Managers, with permission")
systemBoundary analytics["Analytics"]
  uc1("1 Read sales reports")
  uc2("2 Get the weekly summary")
  uc3("3 See costs and margins")
  uc4("4 Export to spreadsheets")
  uc5("5 See delivery sales and commissions")
  uc6("6 See returning guests")
  uc7("7 See no-shows and cancellations")
  uc8("8 See hours against sales, and tips")
  uc9("9 Follow today's service live")
  uc10("10 Read what changed and why")
  uc11("11 Get notices")
  uc12("12 See how the room is used")
  uc13("13 See what guests look for on the menu")
  uc14("14 Ask the agent about the numbers")
  uc15("15 Enjoy the weekly look back")
end
owner --> uc1
owner --> uc2
owner --> uc3
owner --> uc4
owner --> uc5
owner --> uc6
owner --> uc7
owner --> uc8
owner --> uc9
owner --> uc10
owner --> uc11
owner --> uc12
owner --> uc13
owner --> uc14
owner --> uc15
manager --|> owner
uc10 ..> : extend uc2
```

## Where it's used

| Where | What happens there |
|---|---|
| Analytics' module in Backoffice | Today's service live; reports over any period, compared with earlier ones; the weekly look back; questions to the agent; exports |
| Email, WhatsApp | The weekly summary, and notices worth acting on |

## What it covers

| Subject | Measures | From |
|---|---|---|
| Sales | By dish, hour, day and staff member; the average bill per party and per person | Orders, Payments |
| The room | Guests served, how long tables are used and how often they turn over, occupancy through the day, waiting time for guests who had to wait | Floor |
| Bookings | No-shows and cancellations by channel; the share of guests who booked | Reservations |
| Costs | Each dish's cost and margin, food cost as a share of sales, waste | Stock |
| Guests | How many return, and how often | CRM |
| Delivery | Sales by platform, and what the platforms' commissions cost | Delivery |
| Staff | Hours worked against sales; tips | Team, Payments |
| The guest menu | Which dishes guests open and filter for, and which they want but end up not getting, to set prices well | `lume-guest` |

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Reports over any period, compared with earlier ones, starting with sales: by dish, hour, day and staff member; the average bill per party and per person | High | High | Orders 1, Payments 1 |
| 2 | A weekly summary by email or WhatsApp | High | Medium | 1 |
| 3 | Costs: each dish's cost and margin, food cost as a share of sales, waste | High | Medium | 1, Stock 3, Stock 7 |
| 4 | Exports to CSV and spreadsheets | Medium | Low | 1 |
| 5 | Delivery: sales by platform, and what the platforms' commissions cost | Medium | Low | 1, Delivery 1 |
| 6 | Guests: how many return, and how often | Medium | Low | 1, CRM 1 |
| 7 | Bookings: no-shows and cancellations by channel; the share of guests who booked | Medium | Low | 1, Reservations 9 |
| 8 | Staff: hours worked against sales; tips | Medium | Low | 1, Team 6 |
| 9 | Today's service, live | Medium | Medium | 1 |
| 10 | What changed and why, pointed out in the summary ("the steak's margin fell 8% since the supplier's price rose") | Medium | Medium | 2 |
| 11 | Notices worth acting on, by email or WhatsApp | Medium | Medium | 1 |
| 12 | The room: guests served, how long tables are used and how often they turn over, occupancy through the day, waiting time for guests who had to wait | Medium | Medium | 1, Floor 2 |
| 13 | The guest menu: which dishes guests open and filter for, and which they want but end up not getting, recorded in `lume-guest` | Medium | Medium | 1, Menu 1 |
| 14 | An agent that answers questions about the numbers in plain words | Medium | High | 1 |
| 15 | A weekly look back in Backoffice, made to be enjoyed | Medium | High | 1 |
