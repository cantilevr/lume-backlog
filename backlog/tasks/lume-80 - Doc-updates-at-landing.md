---
id: LUME-80
title: Doc updates at landing
status: To Do
assignee: []
created_date: '2026-11-27T01:14:00Z'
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

Built from: doc-6 Doc updates at landing; plugin/skills/doc-updates/SKILL.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The workflow collects the "Docs to update" sections of the milestone's merged PRs and Claude Code's GitHub Action applies them, following plugin/skills/doc-updates/SKILL.md, in one lume-backlog PR titled `LUME-0: apply the docs of <milestone>`
- [ ] #2 That PR also marks the deliverable Delivered with the date in its release document
- [ ] #3 It opens the PRs that delete the landed pages' designs in lume-designs and the apps, as the doc-updates skill says
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
