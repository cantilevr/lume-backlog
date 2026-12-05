---
id: LUME-88
title: Images for amd64 and arm64
status: To Do
assignee: []
created_date: '2026-12-05T02:06:45Z'
labels: []
milestone: m-0
dependencies: []
type: chore
project: lume-api
ordinal: 76100
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6: Cleanups and watching. lume moves to Oracle Cloud's free Ampere nodes, which are arm64, and lume-api's image is amd64 only. Agreed with the user: the jar is built once, on the build platform, and only the small runtime stage is built per architecture, so no ARM runner is needed.

Built from: lume-api's Dockerfile and release workflow
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every released lume-api image is one manifest holding linux/amd64 and linux/arm64
- [ ] #2 The arm64 image starts and answers its health check
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
