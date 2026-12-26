---
id: LUME-391
title: 'lume-designs: take lume-tokens 0.0.x'
status: To Do
assignee: []
created_date: '2026-12-26T14:56:33Z'
labels:
  - lume-designs
dependencies:
  - LUME-380
type: chore
ordinal: 312000
workflow_history:
  - at: '2026-12-26T14:56:33Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
New: lume-tokens 0.0.x, from 0.1.0. Its sizes went from px to rem on the way. CI here checks only commit messages, so the pull request says the build was run.
Goes away: lume-tokens 0.1.0.

Integration branch: chore/commit-hash-versions

Docs to update: none.
The pull request's own "Docs to update" says none: LUME-393 changes lume-backlog's documents.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The designs install and build on lume-tokens 0.0.x
- [ ] #2 At a 16px root every design looks as before
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
