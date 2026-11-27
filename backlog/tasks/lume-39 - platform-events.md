---
id: LUME-39
title: 'platform: events'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-31
  - LUME-35
  - LUME-37
  - LUME-38
  - LUME-5
  - LUME-8
type: feature
project: lume-api
ordinal: 39000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/platform/event/events.md, patterns/events.md, platform/jobs/jobs.md, patterns/metrics.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A listener gets an event after its publisher's commit, never after a rollback
- [ ] #2 A failed delivery is retried by the "Retry events" job every minute, and delivered events over 90 days old are deleted daily
- [ ] #3 The trace continues from the publisher into the listener; lume.event.delivery and lume.event.stuck are measured
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
