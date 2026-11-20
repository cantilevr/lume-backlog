---
id: doc-16
title: Team
type: specification
created_date: '2026-11-20T20:05:00Z'
updated_date: '2026-11-20T20:05:00Z'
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
| The POS app | Signing in with a PIN clocks a staff member in |

## Capabilities

- Team members, invited by the owner or manager.
- Roles, which decide what each person can do in each product. Accounts start with default roles;
  customers can later change them and create their own.
- Shifts: who works when.
- Schedule: staff see their own shifts in `lume-staff`.
- Clocking in and out in `lume-staff`, and clocking in automatically when signing in to the POS app with
  a PIN.
- Venues: once an account has several, a team member belongs to the account and is assigned to one or
  more venues, with a role in each.

## Not planned

Tasks; payroll.

## Open

- Whether signing out of the POS app clocks a staff member out.
