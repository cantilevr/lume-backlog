---
id: LUME-376
title: 'lume-infra: a cancelled plan never leaves Terraform''s state locked'
status: To Do
assignee: []
created_date: '2026-12-25T19:19:08Z'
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
