---
id: doc-36
title: Reservations release
type: specification
created_date: '2026-11-23T23:43:00Z'
updated_date: '2026-11-24T19:05:00Z'
---
The deliverables of the Reservations release, in order. Each deliverable is one milestone, named after
it ("Reservations: Availability"). The numbers are capabilities in the product and app docs named before
them.

| # | Deliverable | Brings | Status |
|---|---|---|---|
| 1 | Phone bookings | **Reservations:** 1 bookings taken by phone and today's bookings in `lume-floor`; the Reserved state; seating guests from their booking | Planned |
| 2 | Availability | **Reservations:** 2 availability worked out from the tables, the expected length of stay and the opening hours | Planned |
| 3 | Confirmation | **Reservations:** 3 a confirmation by SMS, with a link to cancel in `lume-guest` | Planned |
| 4 | TheFork | **Reservations:** 4 bookings from TheFork | Planned |
| 5 | Notifications | **Backoffice:** 10 notifications, first for bookings and cancellations that come in without staff | Planned |
| 6 | Assigned table | **Reservations:** 5 a table assigned automatically when a booking is made | Planned |
| 7 | Booking limits | **Reservations:** 6 guests arriving per 15 minutes, closed dates, tables kept for walk-ins | Planned |
| 8 | WhatsApp | **Reservations:** 7 booking by WhatsApp, with an agent that books automatically | Planned |
| 9 | Layout recompute | **Reservations:** 11 every new booking makes Floor recompute the best layout | Planned |
| 10 | Google | **Reservations:** 12 bookings from Google | Planned |

TheFork, WhatsApp and Google need TheFork, Meta and Google to approve lume first. A deliverable whose
approval has not come when its turn does moves to the end of its stage, as the Roadmap says.

Reservations 9, no-shows recorded, ships with the Analytics release, which needs it.

## Later

Low-value deliverables, in the order customers ask for them.

| Deliverable | Brings |
|---|---|
| Reminders | **Reservations:** 8 reminders by SMS |
| Bookings on a phone | **Reservations:** 13 today's bookings, and bookings taken by phone, in `lume-staff` |
