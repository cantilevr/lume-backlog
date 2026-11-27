---
id: LUME-30
title: 'platform: metrics'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-29
type: feature
project: lume-api
ordinal: 30000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/patterns/metrics.md, modules/platform/observability/metrics.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The management port's /actuator/prometheus exposes the request and lume.use_case meters in patterns/metrics.md; readiness is DOWN without the database
- [ ] #2 A metric tag ending in `_id` stops the app at startup (MetricTagGuard)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
