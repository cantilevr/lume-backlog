---
id: LUME-80
title: Doc updates per task
status: To Do
assignee: []
created_date: '2026-11-27T01:14:00Z'
updated_date: '2026-12-07T12:45:14Z'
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
