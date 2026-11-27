---
id: LUME-4
title: The workflow code repos call
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T03:40:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-3
  - LUME-81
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
- [ ] #1 A reusable workflow, called from a repo's CI, recognising the integration branch as doc-6 "Task status" says, sends the task-status event with the pull request's repo and number: `started` when a `lume-<n>/...` branch's pull request opens as a draft, `ready` when it is ready for review, and `merged` when it merges into the integration branch, or into main for a lume-backlog task
- [ ] #2 A repo only adds a call to it, which mints a token from LUME_BOT_APP_ID and LUME_BOT_PRIVATE_KEY; lume-backlog's own CI calls it too
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
