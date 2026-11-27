---
id: LUME-29
title: 'platform: logs, traces and Sentry'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-28
type: feature
project: lume-api
ordinal: 29000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/patterns/logging.md, tracing.md; modules/platform/observability/logging.md, tracing.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every request logs one line with its route, status, refusal code and trace id; emails and phone numbers in a line are masked
- [ ] #2 Every response carries the trace id header, and a 5xx's body shows it as the reference
- [ ] #3 An unexpected error reaches Sentry with personal data masked
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
