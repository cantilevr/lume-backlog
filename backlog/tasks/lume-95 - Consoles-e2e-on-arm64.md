---
id: LUME-95
title: Console's e2e on arm64
status: To Do
assignee: []
created_date: '2026-12-06T14:14:56Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-88
type: chore
project: lume-console
ordinal: 81000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. lume-api's images hold linux/amd64 and linux/arm64 (LUME-88) only because DigitalOcean's cluster and Console's end-to-end tests run on amd64. Once DigitalOcean goes (LUME-94), the end-to-end tests are the last reason to build amd64; they move to GitHub's arm64 runners (ubuntu-24.04-arm, free for public repos) so lume-api can drop it.

Built from: lume-console's check workflow and e2e/compose.yaml
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Console's end-to-end tests run on an arm64 runner, against lume-api's arm64 image, and pass
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
