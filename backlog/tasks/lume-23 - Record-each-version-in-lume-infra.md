---
id: LUME-23
title: Record each version in lume-infra
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-27T10:16:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-22
type: chore
project: lume-api
ordinal: 23000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-6 Until staging exists; lume-infra docs/README.md The GitHub App
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge into the integration branch commits its version to lume-infra's `environments/production/lume-api/values.yaml` on the same integration branch, as `lume-bot`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
