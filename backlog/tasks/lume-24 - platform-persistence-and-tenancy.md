---
id: LUME-24
title: 'platform: persistence and tenancy'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-23
type: feature
project: lume-api
ordinal: 24000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/patterns/tenancy.md; modules/platform/persistence/persistence.md; platform/testing/testing.md; patterns/metrics.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Flyway migrates on start as `lume_owner`, and every request and job runs as `lume_app`
- [ ] #2 A row carrying one account's id can't be read or written from another account's call, through row-level security, proven by a test
- [ ] #3 Tests run against a real Postgres from Testcontainers, sharing one container, with the test base classes in platform/testing/testing.md
- [ ] #4 /health answers DOWN when the database can't be reached
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
