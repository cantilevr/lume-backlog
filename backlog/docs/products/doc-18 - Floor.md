---
id: doc-18
title: Floor
type: specification
created_date: '2026-11-20T20:29:00Z'
updated_date: '2026-11-24T02:09:00Z'
---
The restaurant's room: its tables, where they are, and what is happening at each one. The manager draws
the room in Backoffice, and the room manager runs it live at the entrance.

## Who uses it

```mermaid
usecase-beta
direction LR
actor owner("Owner or manager")
actor room("Room manager")
actor waiter("Waiters, with permission")
actor guest("Guests")
systemBoundary floor["Floor"]
  uc1("1 Draw rooms and tables")
  uc2("2 Seat walk-ins, set table states")
  uc3("3 Keep the waiting list")
  uc4("4 Set the length of stay, see estimated waits")
  uc5("5 Join tables")
  uc6("6 Get a suggested table")
  uc7("7 Undo a change to a table")
  uc8("8 Manage the floor on a phone")
  uc9("9 See the Ordered and Paying states")
end
owner --> uc1
room --> uc2
room --> uc3
guest --> uc3
owner --> uc4
room --> uc4
room --> uc5
room --> uc6
room --> uc7
waiter --> uc8
room --> uc9
```

## Where it's used

| Where | What happens there |
|---|---|
| Floor's module in Backoffice | Drawing rooms and tables on the floor plan; the expected length of stay |
| `lume-floor` | Running the room live, on a shared tablet at the entrance |
| `lume-staff` | The same as `lume-floor`, on a phone |

## What the floor holds

- **Room:** a floor plan the manager draws.
- **Table:** a number, a number of seats, a shape, and a position on the plan. Tables can be joined for
  bigger groups.

## Table states

| State | Set |
|---|---|
| Free | By hand |
| Free, with a booking within the expected length of stay (showing how long until it) | Automatically, from Reservations |
| Reserved | Automatically, from Reservations |
| Seated | By hand |
| Ordered | Automatically, from Orders |
| Paying | Automatically, from Payments |
| Cleaning | By hand |

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Rooms and tables drawn on a floor plan, in Backoffice | High | Medium | Backoffice 1 |
| 2 | Every table's state, live in `lume-floor`, set by hand (free, seated, cleaning); seating walk-ins | High | High | 1, Team 2, Team 3 |
| 3 | A waiting list for walk-ins when the restaurant is full, with a text message sent automatically when their table is free | High | Medium | 2 |
| 4 | An expected length of stay, set by the restaurant, used to estimate when tables free up, and an estimated wait for each party on the waiting list. A table can be used more than once in a service, and bookings are not tied to fixed times | Medium | Low | 3 |
| 5 | Tables joined for bigger groups | Medium | Medium | 2 |
| 6 | A suggested table for arriving guests, from their party size and the tables free | Medium | Low | 2 |
| 7 | Undo: the last change to a table undone, in `lume-floor` | Low | Low | 2 |
| 8 | The floor in `lume-staff`, on a phone | Low | Medium | 2, Team 1 |
| 9 | The Ordered and Paying states, set automatically | Medium | Low | 2, Orders 1, Payments 1 |

Bookings on the floor are Reservations': the Reserved state and seating from a booking (Reservations 1), bookings placed on tables and the suggested table taking bookings into account (Reservations 5, 11). The consent to marketing asked when a guest joins the waiting list is CRM's (CRM 2).
