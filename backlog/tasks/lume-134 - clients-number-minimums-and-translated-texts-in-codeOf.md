---
id: LUME-134
title: 'clients: number minimums and translated texts in codeOf'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:30Z'
updated_date: '2026-12-10T12:55:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-133
type: feature
project: lume-api
ordinal: 109000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `modules/platform/web/openapi.md`. Changes the clients' `codeOf` (`clients/mutator/src/code-of.ts`), which on `main` reads every Zod `too_small` as `required` or `too_short`, and `fieldsOf`, which follows a map to its values; `codeOf` reads an issue on one by its key, nullable or not. Tested in the mutator against the generated `AddWineBody`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A vintage below 1800, or units below 1, in an `AddWineBody` gives the schema's `too_small` or `x-codes` code before sending.
- [ ] #2 A Portuguese name over 120 characters gives `listing.name.too_long` on `name.pt` before sending, whether the name is nullable or not.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `modules/platform/web/openapi.md` (the rule→code table, `x-codes`, and "The clients": `codeOf` and `fieldsOf`).

On `cellar/catalogue` today, against the generated `AddWineBody`: a vintage of 1799 gives `cellar.vintage.too_short`, 0 units gives `listing.offer.units.required`, and a `name.pt` of 121 characters gives `request.field.malformed`.

- **Number minimums**, `mutator/src/code-of.ts`: `ruleOf` reads a `too_small` on a number (Zod's `origin` `number` or `bigint`) as `too_small`, so `codesOf` maps it to the schema's `x-codes` (`cellar.vintage.invalid`, `listing.offer.units_invalid`, `listing.quantity.invalid`, `cellar.alcohol.invalid`), or else to `<schema>.too_small`. A `too_small` on text or a list keeps today's reading: `required` at a minimum of 1, else `too_short`.
- **Translated texts**, `scripts/extras.ts`: `valueTypesIn` follows a map's `additionalProperties` to its value type. In `fieldsOf` the map's key is written `*`, meaning any language (agreed): `fieldsOf.AddWineBody["name.*"]` is `listing.name`, `["offers[].label.*"]` is `listing.label`. One entry covers every language, so a new language needs nothing here.
- **`codeOf`** looks up an issue's path as it is, then with its last key as `*`, so `name.pt` finds `name.*`. That works whether the map is nullable or not: Zod reports the value's issue at `name.pt` either way.
- **Tests**, `test/mutator.test.ts`, against `app.schemas.AddWineBody`: vintage 1799, units 0, volume 0, alcohol -1 and 251; `name.pt` and `notes.en` too long, an offer's `label.pt` too long. A non-nullable map and a number minimum without `x-codes` (`<schema>.too_small`) are checked through `codeLookup` with small hand-made Zod schemas, since no request has either yet. `test/clients.test.ts` checks `fieldsOf.AddWineBody`.
- **Docs**: `openapi.md`, on `fieldsOf`: `*` stands for any key of a map, beside `[]` for an array's index.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: one `fieldsOf` entry for any language (`name.*`), not one per language, so adding a language is easy. The language stays in the field (`name.pt`), not in the code: the API answers `listing.name.too_long` on `name.pt`.
<!-- SECTION:NOTES:END -->
