---
id: LUME-75
title: 'identity: link and session sweeps'
status: To Do
assignee: []
created_date: '2026-11-27T01:14:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-74
type: feature
project: lume-api
ordinal: 75000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching.

Built from: lume-api docs/modules/identity/use-cases/delete-dead-links.md, delete-ended-sessions.md, jobs.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Daily, links a day past being used, cancelled or expired, and sessions 30 days past ending, are deleted, and nothing else
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
