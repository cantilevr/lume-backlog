---
id: doc-21
title: Reservations
type: specification
created_date: '2026-11-20T21:20:00Z'
updated_date: '2026-11-21T01:26:00Z'
---
Bookings for a restaurant's tables, taken from every channel guests use and placed on the floor
automatically.

## Who uses it

| Who | Uses Reservations to |
|---|---|
| Guests | Book through TheFork, Google, WhatsApp, Restaurant apps or by phone |
| Room manager and staff | See today's bookings, take bookings by phone |
| Owner or manager | Set the booking rules |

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

- Bookings from TheFork, Google, WhatsApp, Restaurant apps and by phone.
- Availability worked out from the tables, the expected length of stay and the opening hours, within the
  restaurant's limits: guests arriving per 15 minutes, closed dates, and tables kept for walk-ins.
- Tables assigned automatically: every new booking makes Floor recompute the best layout. Bookings
  already seated, or arriving within a set time (15 minutes by default, changed in the booking rules),
  are not moved.
- A confirmation when the guest books, by WhatsApp or SMS, matching how they booked, with a link to
  cancel. Reminders the same way.
- Cancellations by the guest, from that link.
- No-shows recorded.
- The guest's consent to marketing, asked when they book, for CRM.

## Not planned

Deposits or a card held as a guarantee; table preferences; guest email.
