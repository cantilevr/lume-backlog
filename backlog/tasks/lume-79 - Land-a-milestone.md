---
id: LUME-79
title: Land a milestone
status: To Do
assignee: []
created_date: '2026-11-27T01:14:00Z'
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

Built from: doc-6 From task to production, Until staging exists; lume-infra docs/README.md Which branch production follows; plugin/skills/landing/SKILL.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The workflow fast-forwards the main of every repo with the milestone's integration branch, except lume-infra and lume-backlog, to its integration branch, as lume-bot, and stops naming the repo when a fast-forward fails
- [ ] #2 Then, in lume-infra, it commits `revision: main` in apps/values.yaml and `console_production_branch = main` to the integration branch, and fast-forwards lume-infra's main onto it, so Argo CD and Pages move to main; no repo releases or redeploys
- [ ] #3 A dry run lists what it would do without changing anything
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
