---
id: LUME-164
title: A task with no milestone gets an integration branch of its own
status: Done
assignee: []
created_date: '2026-12-08T16:32:03Z'
updated_date: '2026-12-08T17:49:00Z'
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
- [x] #1 A code-repo task with no milestone names its integration branch, <type>/<what-it-does>, and check-tasks.sh refuses one that does not
- [x] #2 The land workflow lands a named integration branch as it lands a milestone's, without marking any deliverable Delivered
- [x] #3 The task, planning and landing skills and doc-6 say such a task branches from and goes into its own integration branch, which is reviewed on staging alone and lands on its own, and that a running milestone rebases after it lands
- [x] #4 Nothing in the skills, doc-6, the README or check-tasks.sh acts on a task's priority
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Agreed in chat. The first plan, counting pull requests into `main` for tasks with no milestone, was dropped: `main` is production, and merges into it would make a running milestone diverge, so landing would stop. Instead, a task with no milestone gets an integration branch of its own, and it goes through the same steps as a milestone, with no exceptions.

- doc-6:
  - a new "Tasks with no milestone" section: a branch from `main`, named `<type>/<what-it-does>` in the task's description and shared by the tasks that land together. Staging runs `main` plus that branch alone while it's reviewed. It lands with the "land milestone" workflow, and a running milestone then rebases.
  - "From task to production", steps 4 and 5; the "Task status" `merged` row and the base paragraph; "Until staging exists". "Urgent fixes" is removed: its path is now the rule.
- Skills:
  - task: §2 Branch and §6 Pull request;
  - planning: the Milestone field names the `Integration branch:` line, and the Priority row goes;
  - landing: a branch as well as a milestone.
- README: the task rules no longer give `High` priority a path.
- `scripts/check-tasks.sh`: a To Do code-repo task with no milestone must name `Integration branch: <type>/<what-it-does>`. The bug-only priority rule goes, since nothing acts on priority now. Existing priorities stay as they are.
- `land-milestone.yml` / `land-milestone.sh`: a `branch` input, `<type>/<what-it-does>`, in place of `milestone`, exactly one of the two. Delivered is marked only for a milestone.
- LUME-113, 114 and 115 get their `Integration branch:` lines.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `scripts/task-event.sh` needs no change: it already counts any base other than `main`.
- The rule applies to To Do tasks only. LUME-116 (lume-cli#6) is already In Review into `foundation/sign-in` under the old rule, and the Done tasks keep their history.
- Branch names given:
  - LUME-113: `chore/parallel-tests`
  - LUME-114: `bug/files-bucket-lifecycle`
  - LUME-115: `chore/jobs-off-in-tests`
- The `backlog` CLI can't clear a priority (`--priority ""` and `none` change nothing). As agreed, priorities are left in place and simply not acted on.
- Fresh review, settled:
  - doc-6's section covers every type but `feature`, and code repos only, as `check-tasks.sh` does; the planning skill and README say "in a code repo".
  - doc-6 says either kind of integration branch rebases onto `main` before it lands whenever `main` has moved under it, which the landing skill's "rebasing first" points to.
  - "The documents describe `main` plus every integration branch not yet landed."
  - The workflow says which input it got, and names the right problem when neither is given.
  - `check-tasks.sh` takes the branch with balanced backticks or none, allows trailing spaces, and fails on a jq error.
- The workflow keeps its name, "land milestone", so the change stays small.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-backlog/pull/16
<!-- SECTION:FINAL_SUMMARY:END -->
