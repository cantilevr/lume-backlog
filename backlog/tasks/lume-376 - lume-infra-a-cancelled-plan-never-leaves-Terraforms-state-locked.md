---
id: LUME-376
title: 'lume-infra: a cancelled plan never leaves Terraform''s state locked'
status: In Review
assignee: []
created_date: '2026-12-25T19:19:08Z'
updated_date: '2026-12-25T23:09:00Z'
labels: []
dependencies: []
type: chore
project: lume-infra
ordinal: 297000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A push to a pull request cancels its running plan. If the plan holds the state's lock, the lock stays, and every plan and apply fails until someone removes it by hand. This happened in LUME-286 and LUME-360. The pull request plan runs with `-lock=false`, since it only reads the state. A plan running during an apply could show an out-of-date result, but `apply` makes its own plan.

Integration branch: chore/plan-without-lock

Docs to update: lume-infra `docs/README.md`, "Terraform's state".
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 After a pull request's plan is cancelled while running, the state has no lock and the next plan succeeds
- [ ] #2 An apply on main still takes the lock
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `.github/workflows/terraform.yml`: the pull request's plan runs with `-lock=false`, in place of `-lock-timeout=5m`, so it never writes the lock file and cancelling it leaves none. The apply is unchanged: it still takes the lock.
- `docs/README.md`, "Terraform's state": who takes the lock, and what a plan during an apply can show.
- Check it on this pull request: cancel a plan while it runs by pushing over it, then see that the state has no lock and the next plan succeeds.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The empty commits are the pushes that cancelled, or tried to cancel, a running plan.
- A pull request branched from `main` before this lands still plans with the lock until it is rebased.
<!-- SECTION:NOTES:END -->
