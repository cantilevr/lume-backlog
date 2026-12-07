---
id: LUME-79
title: Land a milestone
status: Done
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-07T12:29:00Z'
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
- [x] #1 The workflow fast-forwards the main of every repo with the milestone's integration branch, except lume-backlog, to its integration branch, as lume-bot; a repo already fast-forwarded is skipped, and it stops naming the repo when a fast-forward fails
- [x] #2 A dry run lists what it would do without changing anything
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
A "land milestone" workflow in lume-backlog, `workflow_dispatch` only, with two inputs: `milestone`, the milestone's title (`Foundation: Sign-in`), and `dry-run`, on by default. Its logic is in `scripts/land-milestone.sh <milestone> <dry-run>`, like `move-task.sh`.

1. The integration branch comes from the title: lower case, `: ` becomes `/`, spaces become `-` (`foundation/sign-in`).
2. A lume-bot token for the whole org lists every `lume-*` repo the app reaches, except lume-backlog.
3. Every repo is checked before anything moves, with `compare/<main sha>...<branch sha>`. If the branch is missing, the repo is not in the milestone and is skipped. `identical` or `behind` means `main` already has the branch, so it is skipped. `ahead` means it will move. `diverged` stops the run and names the repo, before any repo moves.
4. A dry run writes that plan to the job summary and stops.
5. Otherwise each repo's `main` moves through `PATCH git/refs/heads/main` with `force=false`, so GitHub refuses anything that isn't a fast-forward. Repos move one at a time, lume-infra last. A refusal stops the run and names the repo with GitHub's reason. A rerun skips the repos already moved.
6. A `concurrency` group keeps two landings from running at once.

Out of scope: checking that the milestone's tasks are Done (the landing skill already has the user check that), promotion (there's no staging yet), and doc updates (LUME-80).

The landing skill's "Land" step says how to run the workflow (dry run first) and what it does today.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **The bot:** the app is `cantilevr-lume-bot`. Its installation covers every repo, with `contents: write` and `workflows: write`. The second matters: lume-api's move brings `.github/workflows` changes, which a ref update without it would refuse. Every code repo's "main and integration branches" ruleset lists the app as an always-bypass actor, so it can move `main` without a pull request or checks.
- **No clone:** `main` moves through the refs API, and GitHub itself enforces the fast-forward (a non-fast-forward `PATCH` returns `422 Update is not a fast forward`).
- **Exact match:** the branch is looked up with `matching-refs` and then filtered to the exact ref, so `foundation/sign-in-2` can't match `foundation/sign-in`.
- **Failures:** any API failure stops the run with a "Stopped" line in the job summary. GitHub's own error is in the log.
- **A mistyped title** skips every repo and exits green. The dry run's table shows that, which is why the dry run comes first.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-backlog/pull/9
<!-- SECTION:FINAL_SUMMARY:END -->
