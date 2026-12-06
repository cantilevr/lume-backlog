---
id: LUME-96
title: Images for arm64 only
status: To Do
assignee: []
created_date: '2026-12-06T14:14:58Z'
updated_date: '2026-12-06T14:15:13Z'
labels: []
milestone: m-0
dependencies:
  - LUME-94
  - LUME-95
type: chore
project: lume-api
ordinal: 82000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. With DigitalOcean gone (LUME-94) and Console's end-to-end tests on arm64, nothing runs lume-api's amd64 image, so releases stop building it and the Dockerfile no longer needs its build stage pinned to the build platform.

Its pull request's Docs to update: lume-api docs/conventions.md, Image.

Built from: lume-api's Dockerfile and release workflow
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every released lume-api image holds only linux/arm64
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
