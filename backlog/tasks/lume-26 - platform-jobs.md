---
id: LUME-26
title: 'platform: jobs'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-25
type: feature
project: lume-api
ordinal: 26000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/modules/platform/jobs/jobs.md; modules/platform/observability/metrics.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A daily job runs once even with two instances, through the job lock table
- [ ] #2 A job runs as System through CurrentCall and sends commands through the dispatcher; until account exists, NoAccountDirectory lists no accounts
- [ ] #3 The test clock moves time in tests, and jobs read it
- [ ] #4 lume.job.run and lume.job.last_success are measured as patterns/metrics.md says
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
