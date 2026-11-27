---
id: LUME-3
title: Move a task on an event
status: Done
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T03:33:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-2
type: chore
project: lume-backlog
ordinal: 3000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty. A task's status follows its pull request (doc-6 Task status).

Built from: doc-6 Task status
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A `repository_dispatch` event naming a task and a stage moves it to In Progress, In Review or Done
- [x] #2 On Done, the task's acceptance criteria and Definition of Done are ticked
- [x] #3 Each event becomes one commit by lume-bot, `LUME-<n>: move to <status>`, and two events at once are applied one after the other
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->
