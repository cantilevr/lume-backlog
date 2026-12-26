---
id: LUME-386
title: 'lume-cellar: take the 0.0.x packages'
status: To Do
assignee: []
created_date: '2026-12-26T14:56:31Z'
labels:
  - lume-cellar
dependencies:
  - LUME-380
  - LUME-381
  - LUME-384
type: chore
ordinal: 307000
workflow_history:
  - at: '2026-12-26T14:56:32Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
New: api client (from 5.0.0), lume-tokens (0.5.0) and lume-cli (2.0.2) at 0.0.x, with what the client's changes since 5.0.0 ask for.
Goes away: the old versions.

Integration branch: chore/commit-hash-versions

Docs to update: none.
The pull request's own "Docs to update" says none: LUME-393 changes lume-backlog's documents.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every @cantilevr package it installs is 0.0.x
- [ ] #2 The catalogue and a wine's page look and work as before
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
