---
id: doc-21
title: Reservations
type: specification
created_date: '2026-11-20T21:20:00Z'
updated_date: '2026-11-24T02:09:00Z'
---
Bookings for a restaurant's tables, taken from every channel guests use and placed on the floor
automatically.

## Who uses it

```mermaid
usecase-beta
direction LR
actor guest("Guests")
actor room("Room manager and staff")
actor owner("Owner or manager")
actor thefork("TheFork")
actor google("Google")
systemBoundary reservations["Reservations"]
  uc1("1 Take a phone booking, seat from a booking")
  uc2("2 Check availability")
  uc3("3 Get a confirmation, cancel from its link")
  uc4("4 Book through TheFork")
  uc5("5 Assign a table automatically")
  uc6("6 Set booking limits")
  uc7("7 Book by WhatsApp")
  uc8("8 Get a reminder by SMS")
  uc9("9 Record no-shows")
  uc10("10 Undo a change to a booking")
  uc11("11 Recompute the layout")
  uc12("12 Book through Google")
  uc13("13 Take bookings on a phone")
end
room --> uc1
guest --> uc1
room --> uc2
guest --> uc3
guest --> uc4
thefork --> uc4
owner --> uc6
guest --> uc7
guest --> uc8
room --> uc10
guest --> uc12
google --> uc12
room --> uc13
uc1 ..> : include uc2
uc1 ..> : include uc5
uc1 ..> : include uc11
uc4 ..> : include uc5
uc4 ..> : include uc11
uc7 ..> : include uc5
uc7 ..> : include uc11
uc12 ..> : include uc5
uc12 ..> : include uc11
uc13 ..> : include uc5
uc13 ..> : include uc11
```

## Where it's used

| Where | What happens there |
|---|---|
| Reservations' module in Backoffice | Bookings and booking rules |
| `lume-floor`, `lume-staff` | Today's bookings; bookings taken by phone |
| WhatsApp | An agent holds the conversation with the guest and books automatically |
| TheFork, Google | Bookings made there come into lume |

## What a booking holds

Name, phone (stored in international format, so CRM can link a guest's bookings and visits), party
size, date and time, allergies (a field of its own), and notes.

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Bookings taken by phone, and today's bookings, in `lume-floor`; the Reserved state; seating guests from their booking | High | Medium | Floor 2 |
| 2 | Availability worked out from the tables, the expected length of stay and the opening hours, shown when taking a booking | High | Medium | 1, Floor 4, Backoffice 3 |
| 3 | A confirmation by SMS when the guest books, with a link to cancel; cancelling from that link in `lume-guest` | Medium | Low | 1 |
| 4 | Bookings from TheFork | High | High | 2 |
| 5 | A table assigned automatically when a booking is made: the best free table, without moving other bookings; the state "Free, with a booking within the expected length of stay"; the suggested table taking the bookings coming into account | Medium | Medium | 2, Floor 6 |
| 6 | Booking limits: guests arriving per 15 minutes, closed dates, tables kept for walk-ins | Medium | Medium | 2 |
| 7 | Booking by WhatsApp: an agent holds the conversation with the guest and books automatically; the confirmation and reminders go by WhatsApp | High | High | 3, 6 |
| 8 | Reminders by SMS | Low | Low | 3 |
| 9 | No-shows recorded | Low | Low | 1 |
| 10 | Undo: the last change to a booking undone, in `lume-floor` | Low | Low | 1 |
| 11 | Every new booking makes Floor recompute the best layout. Bookings already seated, or arriving within a set time (15 minutes by default, changed in the booking rules), are not moved | Medium | High | 5 |
| 12 | Bookings from Google | Medium | High | 2 |
| 13 | Today's bookings, and bookings taken by phone, in `lume-staff` | Low | Medium | 1, Team 1 |

Items 4, 7 and 12 need TheFork, Meta and Google to approve lume first. Bookings from Restaurant apps are Restaurant apps' (Restaurant apps 3). The consent to marketing asked when a guest books is CRM's (CRM 2).

## Not planned

Deposits or a card held as a guarantee; table preferences; guest email.
