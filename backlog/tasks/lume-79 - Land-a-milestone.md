---
id: LUME-79
title: Land a milestone
status: In Progress
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-07T12:20:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-78
type: chore
project: lume-backlog
ordinal: 79000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7: Landing.

Built from: doc-6 From task to production, Until staging exists; plugin/skills/landing/SKILL.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The workflow fast-forwards the main of every repo with the milestone's integration branch, except lume-backlog, to its integration branch, as lume-bot; a repo already fast-forwarded is skipped, and it stops naming the repo when a fast-forward fails
- [ ] #2 A dry run lists what it would do without changing anything
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
A "land milestone" workflow in lume-backlog, `workflow_dispatch` only, with two inputs: `milestone`, the milestone's title (`Foundation: Sign-in`), and `dry-run`, on by default. Its logic is in `scripts/land-milestone.sh <milestone> <dry-run>`, like `move-task.sh`.

1. The integration branch comes from the title: lower case, `: ` becomes `/`, spaces become `-` (`foundation/sign-in`).
2. A lume-bot token for the whole org lists every `lume-*` repo the app reaches, except lume-backlog.
3. Every repo is checked before anything moves, with `compare/main...<branch>`. If the branch is missing, the repo is not in the milestone and is skipped. `identical` or `behind` means it was already fast-forwarded and is skipped. `ahead` means it will move. `diverged` stops the run and names the repo, before any repo moves.
4. A dry run writes that plan to the job summary and stops.
5. Otherwise each repo's `main` moves through `PATCH git/refs/heads/main` with `force=false`, so GitHub refuses anything that isn't a fast-forward. Repos move one at a time, lume-infra last. A refusal stops the run and names the repo. A rerun skips the repos already moved.
6. A `concurrency` group keeps two landings from running at once.

Out of scope: checking that the milestone's tasks are Done (the landing skill already has the user check that), promotion (there's no staging yet), and doc updates (LUME-80).

The landing skill's "Land" step gets the workflow's inputs and the dry run.
<!-- SECTION:PLAN:END -->
