---
id: LUME-383
title: 'lume-api: the emails take lume-tokens 0.0.x'
status: To Do
assignee: []
created_date: '2026-12-26T14:56:30Z'
labels:
  - lume-api
dependencies:
  - LUME-380
type: chore
ordinal: 304000
workflow_history:
  - at: '2026-12-26T14:56:30Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`emails/` is on lume-tokens 0.1.0, whose sizes are px. They are rem now, which not every email client reads.

New: lume-tokens 0.0.x; `minimumReleaseAgeExclude: ["@cantilevr/*"]` in `emails/pnpm-workspace.yaml`, as the other repos have, so a fresh version installs at once; the sizes `Layout.tsx` uses (`radius.base`, `size.controlTouch`) converted to px at 16px to the rem.
Goes away: lume-tokens 0.1.0.

Integration branch: chore/commit-hash-versions

Docs to update: lume-api `docs/modules/notification/emails.md`, where px comes from.
The pull request's own "Docs to update" says none: LUME-393 changes lume-backlog's documents.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The built emails' HTML is the same as before the upgrade, with no rem
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
