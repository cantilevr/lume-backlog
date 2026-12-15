---
id: LUME-215
title: Record each version in lume-infra
status: To Do
assignee: []
created_date: '2026-12-15T00:43:41Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-212
type: chore
project: lume-cellar
ordinal: 173000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from doc-6 (Until staging exists) and lume-api's release workflow, which does the same for lume-api.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge into the integration branch, or a rebuild, commits its version to lume-infra's lume-cellar values on lume-infra's branch of the same name, as lume-bot
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
