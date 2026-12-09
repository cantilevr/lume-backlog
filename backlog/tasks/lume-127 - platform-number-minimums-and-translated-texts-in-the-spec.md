---
id: LUME-127
title: 'platform: number minimums and translated texts in the spec'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:13Z'
updated_date: '2026-12-09T16:59:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `ValueSchema.Number` gains `minimum`, written as the spec's `minimum` beside `maximum`; `ValueRules` gains `TOO_SMALL` (`too_small`), so `codeOf` gives `<schema>.too_small`, or the schema's own from `x-codes`.
- A translated text in a request is a `Map<String, String>` field with `@field:Schema(ref = "#/components/schemas/listing.name")`, as every other value field refers to its value type. springdoc writes that field as a plain `$ref` without asking the converters, so a new `ModelConverter` in `platform/web`, `TranslatedTextSchemas`, beside `ChangeSchemas`, rewrites it on the model: a `Map` field whose schema is a `$ref` becomes `{type: object, additionalProperties: {$ref}}`. It also rewrites the `$ref` inside a nullable `Change`'s `oneOf`, whichever converter runs first.
- Tests: the test module gets value schemas (a number with a minimum, one naming its own `too_small` in `x-codes`) and a request with a translated text, a nullable one and a `Change` of one. `ValueSchemasTest` runs the customiser on them; `TranslatedTextSchemasTest` runs `ModelConverters`, as `ChangeSchemasTest` does. `openapi.json` doesn't change.
- Docs: `platform/web/openapi.md` names the converter and the minimum.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: the map field refers to its value type with the same `@Schema(ref)`; the checks are unit tests on the test module's fixtures, not a Spring spec test.
<!-- SECTION:NOTES:END -->
