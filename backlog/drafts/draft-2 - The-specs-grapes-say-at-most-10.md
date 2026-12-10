---
id: DRAFT-2
title: The spec's grapes say at most 10
status: Draft
assignee: []
created_date: '2026-12-10T21:21:58Z'
labels:
  - cellar
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
AddWineRequest's `grapes` has no `maxItems` in lume-api's OpenAPI spec, though the domain refuses an 11th grape (`cellar.grapes.too_many`, `{max: 10}`). So the client's `AddWineBody` has no `.max(10)` and no constant for it, and Console can't take the limit from the spec, as `forms.md` says every rule is.

Found during LUME-140 (2026-12-10): the user agreed that `TagsField` takes `max` from the page for now, and that this draft asks for `maxItems: 10` on `grapes` (add and change) so LUME-141 can read the client's constant (`addWineBodyGrapesMax`) rather than writing 10.

Project: lume-api (the request's schema, `CellarValueSchemas`), then a client release. "No grape twice, case and accents ignored" can't be said in the spec (`uniqueItems` is exact), so it stays a prop of `TagsField`.
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
