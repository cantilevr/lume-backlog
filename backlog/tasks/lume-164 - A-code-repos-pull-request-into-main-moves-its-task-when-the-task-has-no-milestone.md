---
id: LUME-164
title: >-
  A code repo's pull request into main moves its task when the task has no
  milestone
status: To Do
assignee: []
created_date: '2026-12-08T16:32:03Z'
labels: []
dependencies: []
type: chore
project: lume-backlog
ordinal: 139000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A task with no milestone has no integration branch, so its pull request goes into main. scripts/task-event.sh drops every code-repo pull request into main, so lume-console's PR #25 merged and left LUME-105 To Do with its Docs to update unapplied; on 2026-12-08 the stages of LUME-105 to LUME-110 and LUME-112 were sent by hand. A task's pull request into main counts when its task has no milestone; a task with a milestone still counts only through its integration branch. The task skill and doc-6 say where a task with no milestone branches from and where its pull request goes.

Built from: scripts/task-event.sh, .github/workflows/send-task-status.yml, .github/workflows/task-status.yml; plugin/skills/task/SKILL.md; doc-6 (Task status, Doc updates)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A code repo's pull request into main for a task with no milestone moves its task to In Progress, In Review and Done, and applies its Docs to update when it merges
- [ ] #2 A code repo's pull request into main for a task with a milestone moves nothing
- [ ] #3 The task skill and doc-6 say a task with no milestone branches from main and its pull request goes into main
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
