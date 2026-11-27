---
id: LUME-81
title: Copy the plan and notes onto the task
status: In Review
assignee: []
created_date: '2026-11-27T03:40:00Z'
updated_date: '2026-11-27T03:44:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-3
type: chore
project: lume-backlog
ordinal: 3500
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty. Agents record their plan and implementation notes in the task's pull request, so the review and its record stay in one place, and never write to `lume-backlog` from a code repo. The task-status workflow copies them onto the task, so the board shows them and lume-bot stays the only writer to `main`.

`actions/create-github-app-token` scopes its token to the current repo unless given `owner: cantilevr`; the workflow needs that to read pull requests in the code repos.

Built from: doc-6 Task status
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A `task-status` event also names the pull request's repo and number, and the workflow copies the "Plan" and "Implementation notes" sections of its description into the task's implementation plan and implementation notes; a missing or empty section leaves that field as it is
- [ ] #2 The stages are `started` (the draft pull request opens: In Progress), `ready` (it is marked ready for review, or opened as a normal pull request: In Review) and `merged` (Done); every event copies the sections, one that moves no status commits `LUME-<n>: update the plan and notes`, and one that changes nothing makes no commit
- [ ] #3 On Done, the task's final summary links its pull request
- [ ] #4 The PR template has "Plan" and "Implementation notes" sections, and the task skill has the agent open a draft pull request with its plan before implementing, and add the notes as it goes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
