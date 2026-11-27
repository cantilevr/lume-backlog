---
id: LUME-21
title: Versions and images
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-20
type: chore
project: lume-api
ordinal: 21000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-6 Versions, First versions
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A PR shows the version oasdiff computes against the openapi.json on the latest GitHub release, or 0.1.0 when there is none
- [ ] #2 The image is built from the multi-stage Dockerfile in docs/conventions.md
- [ ] #3 A merge into the integration branch tags that version, stores openapi.json on its GitHub release, and pushes an image tagged with the version and the SHA to GHCR; a push to main never releases
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
