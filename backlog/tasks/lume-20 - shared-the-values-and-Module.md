---
id: LUME-20
title: 'shared: the values and Module'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-19
type: feature
project: lume-api
ordinal: 20000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/modules/shared/values.md, patterns/modules.md, modules/platform/web/openapi.md; vision doc-2
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `Module` lists the base modules and every product in Product lines (doc-2), each marked product or not
- [ ] #2 `shared`'s values appear in the spec with their rules and codes as openapi.md's table says, and a test checks each value type's codes match the domain's
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
