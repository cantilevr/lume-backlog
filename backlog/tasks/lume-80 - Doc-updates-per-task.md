---
id: LUME-80
title: Doc updates per task
status: In Progress
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-07T12:45:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-79
type: chore
project: lume-backlog
ordinal: 80000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 7: Landing.

Built from: doc-6 Doc updates; plugin/skills/doc-updates/SKILL.md; agreed in chat: a task's docs are updated when it merges, not when its milestone lands
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 When a code repo's task pull request merges with a "Docs to update" other than "none", Claude Code's GitHub Action applies it, following the doc-updates skill, in a lume-backlog pull request titled `LUME-<n>: apply the docs of <repo>#<pr>`; "none" opens nothing
- [ ] #2 doc-6 and the skills say a task changes its own repo's docs in its pull request, and its "Docs to update" names only lume-backlog's
- [ ] #3 The land milestone workflow refuses to land while a doc pull request is open in lume-backlog
- [ ] #4 Landing marks the deliverable Delivered, with the date, in its release document; the landing skill deletes the landed pages' designs by hand
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Documents are updated when each task merges, not when its milestone lands (agreed in chat).

- `scripts/section.sh`: prints a level-two section of a pull request description, without the template's comments. `move-task.sh` uses it instead of its own copy.
- `task-status.yml` gets a second job, `docs`, on a `merged` event from any repo but `lume-backlog`. It reads the pull request's "Docs to update"; when it is not "none", Claude Code's GitHub Action (on `CLAUDE_CODE_OAUTH_TOKEN`) applies it following the doc-updates skill and writes the pull request's description. The job then commits as lume-bot on `docs/<repo>-<pr>` and opens `LUME-<n>: apply the docs of <repo>#<pr>` into `main`. The agent can edit files but not push; the job does that.
- `land-milestone.sh` stops while any `docs/` pull request is open in `lume-backlog`, dry run included.
- `scripts/mark-delivered.sh` marks the milestone's deliverable `Delivered <date>` in its release document; the land milestone workflow runs it after the fast-forwards, and commits it to `main` as lume-bot.
- In this pull request, since its docs are in this repo: doc-6 (Task status, lume-backlog's own tasks, Doc updates), doc-33 (Sign-in's Brings), the doc-updates, landing, task and planning skills, and the pull request template's comment.
<!-- SECTION:PLAN:END -->
