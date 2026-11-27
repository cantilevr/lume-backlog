---
id: LUME-4
title: The workflow code repos call
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-3
type: chore
project: lume-backlog
ordinal: 4000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-6 Task status, lume-backlog's own tasks; lume-infra docs/README.md The GitHub App
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A reusable workflow, called from a repo's CI, recognising the integration branch as doc-6 "Task status" says, sends LUME-3's event on the first push of a `lume-<n>/...` branch, on its PR opening, and on its merge into the integration branch, or into main for a lume-backlog task
- [ ] #2 A repo only adds a call to it, which mints a token from LUME_BOT_APP_ID and LUME_BOT_PRIVATE_KEY; lume-backlog's own CI calls it too
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
