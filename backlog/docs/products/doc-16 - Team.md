---
id: doc-16
title: Team
type: specification
created_date: '2026-11-20T20:05:00Z'
updated_date: '2026-11-24T02:09:00Z'
---
The restaurant's team: who works there, in which role, and when. The owner or manager runs it in
Backoffice; staff see their part in `lume-staff`.

## Who uses it

```mermaid
usecase-beta
direction LR
actor owner("Owner or manager")
actor staff("Staff")
systemBoundary team["Team"]
  uc1("1 Invite team members")
  uc2("2 Give default roles")
  uc3("3 Use a personal PIN")
  uc4("4 Plan shifts")
  uc5("5 See their schedule")
  uc6("6 Clock in and out")
  uc7("7 Undo a clock-in or clock-out")
  uc8("8 Change roles, create custom ones")
  uc9("9 Clock in by signing in to lume-pos")
end
owner --> uc1
owner --> uc2
staff --> uc3
owner --> uc4
staff --> uc5
staff --> uc6
staff --> uc7
owner --> uc8
staff --> uc9
uc9 --|> uc6
```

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
