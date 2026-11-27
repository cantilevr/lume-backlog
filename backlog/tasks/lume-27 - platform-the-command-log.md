---
id: LUME-27
title: 'platform: the command log'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-26
type: feature
project: lume-api
ordinal: 27000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/modules/platform/command/command-log.md, patterns/commands.md, platform/jobs/jobs.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The same command id sent twice is carried out once, and the second answer is the first's
- [ ] #2 A transaction claims its command and writes it to the log as command-log.md says; a @Transactional method with no single @InAccount parameter, or two LockSpace entries with one number, fail a test
- [ ] #3 The hourly "Clear results" job clears results over 24 hours old and stale claims over an hour old
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
