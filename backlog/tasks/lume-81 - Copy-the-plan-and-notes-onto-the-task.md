---
id: LUME-81
title: Copy the plan and notes onto the task
status: Done
assignee: []
created_date: '2026-11-27T03:40:00Z'
updated_date: '2026-11-27T03:58:00Z'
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
- [x] #1 A `task-status` event also names the pull request's repo and number, and the workflow copies the "Plan" and "Implementation notes" sections of its description into the task's implementation plan and implementation notes; a missing or empty section leaves that field as it is
- [x] #2 The stages are `started` (the draft pull request opens: In Progress), `ready` (it is marked ready for review, or opened as a normal pull request: In Review) and `merged` (Done); every event copies the sections, one that moves no status commits `LUME-<n>: update the plan and notes`, and one that changes nothing makes no commit
- [x] #3 On Done, the task's final summary links its pull request
- [x] #4 The PR template has "Plan" and "Implementation notes" sections, and the task skill has the agent open a draft pull request with its plan before implementing, and add the notes as it goes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. `scripts/move-task.sh` takes the PR's description and URL too. It copies the "Plan" and "Implementation notes" sections onto the task, moves the status for the new stages `started`, `ready` and `merged`, and links the PR in the final summary on Done.
2. `task-status.yml` reads the PR named in the payload (`repo`, `pr`) with an organisation-wide lume-bot token.
3. The PR template gets the two sections, and the task skill opens a draft PR with the plan first.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The sections are read up to the next level-two heading, without the template's HTML comments and with GitHub's `\r\n` normalised. A plan can hold `###` headings, but no `##` heading.
- An identical `backlog task edit` leaves the file untouched, so the script compares the task's plan, notes and summary before and after to tell an update from no change.
- A branch needs a commit before GitHub opens a PR, so the skill starts a task with an empty commit.
- The planning skill's Status row described In Review as "pull request open", so it is updated to the draft and ready stages.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-backlog/pull/4
<!-- SECTION:FINAL_SUMMARY:END -->
