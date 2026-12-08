---
id: LUME-164
title: >-
  A code repo's pull request into main moves its task when the task has no
  milestone
status: In Progress
assignee: []
created_date: '2026-12-08T16:32:03Z'
updated_date: '2026-12-08T17:00:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Agreed in chat: the check lives on the sending side, in `scripts/task-event.sh`.

- `scripts/task-event.sh`: a code repo's pull request into `main` counts when its task has no milestone. The script reads the `milestone:` line in the front matter of `backlog/tasks/lume-<n> - *.md`. A task that has a milestone still counts only into a base other than `main`. A task with no file sends nothing, as a branch that isn't a task's does now. lume-backlog's own rule, into `main` only, stays.
- `.github/workflows/send-task-status.yml`: the sparse checkout of lume-backlog `main` takes `backlog/tasks` as well as `scripts`. The payload and `task-status.yml` don't change.
- doc-6: "Task status" (the `merged` row, and the line on a pull request's base) and "Doc updates" (its first sentence) say a task with no milestone goes into `main`.
- `plugin/skills/task/SKILL.md`: §2 Branch and §6 Pull request say the same.
- Checks: run the script locally for each case (no milestone into `main`, a milestone into `main`, a milestone into its integration branch, an unknown task, lume-backlog into `main` and into another base) and list them here. No script tests, since lume-backlog has none for its tooling. #1 is checked end to end on the next pull request into `main` for a task with no milestone.
- Skipped as an edge case, agreed: a task given a milestone after its pull request into `main` opened stops moving.
<!-- SECTION:PLAN:END -->
