---
id: doc-18
title: Floor
type: specification
created_date: '2026-11-20T20:29:00Z'
updated_date: '2026-11-20T21:28:00Z'
---
The restaurant's room: its tables, where they are, and what is happening at each one. The manager draws
the room in Backoffice, and the room manager runs it live at the entrance.

## Who uses it

| Who | Uses Floor to |
|---|---|
| Owner or manager | Draw the room and set it up |
| Room manager | Seat guests, see every table's state, keep the waiting list |
| Waiters, with permission | See and manage the floor |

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

- Rooms and tables drawn on a floor plan, with tables joined for bigger groups.
- Every table's state, live.
- Seating guests, from a booking or as walk-ins.
- Bookings placed on tables automatically: every new booking recomputes the best layout. Bookings
  already seated, or arriving within a set time (15 minutes by default), are not moved.
- A suggested table for guests arriving, from their party size, the tables free and the bookings coming.
- A waiting list for walk-ins when the restaurant is full, with an estimated wait for each party, and a
  text message sent automatically when their table is free. Joining it asks the guest's consent to
  marketing, for CRM.
- An expected length of stay, set by the restaurant, used to estimate when tables free up. A table can
  be used more than once in a service, and bookings are not tied to fixed times.
