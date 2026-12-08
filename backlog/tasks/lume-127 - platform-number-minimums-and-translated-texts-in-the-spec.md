---
id: LUME-127
title: 'platform: number minimums and translated texts in the spec'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:13Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-126
type: feature
project: lume-api
ordinal: 102000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `modules/platform/web/openapi.md`. Builds `ValueSchema.minimum`, coded `<schema>.too_small`, and writes a translated text (`Map<String, String>` in requests) as a map in the spec, its `additionalProperties` being its value type (`listing.name`). Checked in lume-api's own tests, against the test module's schemas.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A number schema with a minimum is written with `minimum` and its `too_small` code, or its `x-codes` one.
- [ ] #2 A request field that's a translated text is a map whose values refer to its value schema.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
