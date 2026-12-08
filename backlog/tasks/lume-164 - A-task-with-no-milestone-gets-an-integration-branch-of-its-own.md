---
id: LUME-164
title: A task with no milestone gets an integration branch of its own
status: In Progress
assignee: []
created_date: '2026-12-08T16:32:03Z'
updated_date: '2026-12-08T17:35:38Z'
labels: []
dependencies: []
type: chore
project: lume-backlog
ordinal: 139000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
A chore or bug with no milestone has no integration branch, and nothing says where its pull request goes. On 2026-12-08, seven went into main, which skips staging, versioning and publishing, and none of them moved their task. A task with no milestone gets an integration branch of its own from main, named in its description; related tasks across repos share it, as a milestone's tasks share theirs. It goes through the same steps as a milestone, and lands with the land workflow, which then takes a milestone or a branch. While it is reviewed, staging runs main plus that branch only; once it lands, a running milestone rebases onto the new main. That makes doc-6's urgent-fix path the rule for every such task, so the path goes, and nothing acts on a bug's priority, which only chose it.

Built from: scripts/check-tasks.sh, scripts/land-milestone.sh, .github/workflows/land-milestone.yml; plugin/skills/task, planning and landing; README.md; doc-6 (From task to production, Task status, Urgent fixes, Until staging exists)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A code-repo task with no milestone names its integration branch, <type>/<what-it-does>, and check-tasks.sh refuses one that does not
- [ ] #2 The land workflow lands a named integration branch as it lands a milestone's, without marking any deliverable Delivered
- [ ] #3 The task, planning and landing skills and doc-6 say such a task branches from and goes into its own integration branch, which is reviewed on staging alone and lands on its own, and that a running milestone rebases after it lands
- [ ] #4 Nothing in the skills, doc-6, the README or check-tasks.sh acts on a task's priority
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
