---
id: LUME-388
title: 'lume-console: take the 0.0.x packages'
status: To Do
assignee: []
created_date: '2026-12-26T14:56:32Z'
labels:
  - lume-console
dependencies:
  - LUME-380
  - LUME-381
  - LUME-384
type: chore
ordinal: 309000
workflow_history:
  - at: '2026-12-26T14:56:32Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
New: api client (from 5.0.0), lume-tokens (0.5.0) and lume-cli (0.4.4) at 0.0.x. Since 5.0.0 the authorization and connection ids are UUIDs in the spec. `e2e/support/seed.ts` runs `lume invite`.
Goes away: the old versions.

Integration branch: chore/commit-hash-versions

Docs to update: none.
The pull request's own "Docs to update" says none: LUME-393 changes lume-backlog's documents.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every @cantilevr package it installs is 0.0.x
- [ ] #2 Connecting an agent and disconnecting it work as before
- [ ] #3 The e2e tests invite their owner through the new lume-cli
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
