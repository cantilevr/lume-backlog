---
id: doc-16
title: Team
type: specification
created_date: '2026-11-20T20:05:00Z'
updated_date: '2026-11-24T00:09:00Z'
---
The restaurant's team: who works there, in which role, and when. The owner or manager runs it in
Backoffice; staff see their part in `lume-staff`.

## Who uses it

| Who | Uses Team to |
|---|---|
| Owner or manager | Manage team members, roles and shifts |
| Staff | See their schedule, clock in and out |

## Where it's used

| Where | What happens there |
|---|---|
| Team's module in Backoffice | Team members, roles and shifts |
| `lume-staff` | A staff member's schedule, clocking in and out |
| The POS app | Signing in with a PIN clocks a staff member in; signing out clocks them out |

## Capabilities

In order of priority. How the order is set is in the README, under "How work is planned".

| # | Capability | Value | Effort | Needs |
|---|---|---|---|---|
| 1 | Team members, invited by the owner or manager, who sign in to `lume-staff` | High | Medium | Backoffice 1 |
| 2 | Default roles, which decide what each person can do in each product. Accounts start with them | High | Medium | 1 |
| 3 | A personal PIN for each team member, for the shared devices | High | Low | 1 |
| 4 | Shifts: who works when | High | Medium | 1 |
| 5 | Schedule: staff see their own shifts in `lume-staff` | Medium | Low | 4 |
| 6 | Clocking in and out in `lume-staff` | Medium | Medium | 1 |
| 7 | Undo: the last clock-in or clock-out undone, in `lume-staff` and `lume-pos` | Low | Low | 6 |
| 8 | Custom roles: customers change the default roles and create their own | Low | Medium | 2 |
| 9 | Clocking in and out by signing in to and out of `lume-pos` with a PIN | Medium | Low | 3, Orders 1 |

Venues, with each team member assigned to one or more of them, are Backoffice's (Backoffice 11).

## Not planned

Tasks; payroll.
