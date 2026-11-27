---
id: LUME-4
title: The workflow code repos call
status: In Progress
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-27T04:00:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. `scripts/task-event.sh` decides the event from a pull request: the task from a `lume-<n>/...` head branch, and the stage: `started` when it opens as a draft, `ready` when it opens as a normal PR or is marked ready for review, `merged` when it closes merged. It sends nothing for any other branch, for a PR closed without merging, or for a base that isn't an integration branch: any base other than `main`, or `main` itself in `lume-backlog` (doc-6, Task status).
2. `.github/workflows/send-task-status.yml`, a reusable workflow (`workflow_call`). It mints a lume-bot token for `lume-backlog` from LUME_BOT_APP_ID and LUME_BOT_PRIVATE_KEY, checks out the script from `lume-backlog`, and sends the `task-status` dispatch with the task, the stage, the repo and the PR number.
3. A repo's only addition is `.github/workflows/report-task-status.yml`: `pull_request` types `opened`, `ready_for_review` and `closed`, calling `cantilevr/lume-backlog/.github/workflows/send-task-status.yml@main` with `secrets: inherit`. `lume-backlog` gets the same file.
4. `scripts/test-task-event.sh` tests the decisions in CI (`scripts.yml`). The sending itself is checked on this PR once the workflow is on `main`.
<!-- SECTION:PLAN:END -->
