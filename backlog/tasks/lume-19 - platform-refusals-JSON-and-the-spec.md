---
id: LUME-19
title: 'platform: refusals, JSON and the spec'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-18
type: feature
project: lume-api
ordinal: 19000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/modules/platform/error/errors.md, web/json.md, web/openapi.md; patterns/requests.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Each refusal kind in platform/error/errors.md answers with its status and a problem details body with its code; a malformed body answers 400 with the fields at fault
- [ ] #2 JSON is read and written as platform/web/json.md says
- [ ] #3 springdoc generates the spec with each endpoint's @Refuses codes, and a test fails when the committed openapi.json differs from it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
