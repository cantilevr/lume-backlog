---
id: LUME-134
title: 'clients: number minimums and translated texts in codeOf'
status: Done
assignee: []
created_date: '2026-12-08T15:25:30Z'
updated_date: '2026-12-10T13:26:00Z'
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
- [x] #1 A vintage below 1800, or units below 1, in an `AddWineBody` gives the schema's `too_small` or `x-codes` code before sending.
- [x] #2 A Portuguese name over 120 characters gives `listing.name.too_long` on `name.pt` before sending, whether the name is nullable or not.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `modules/platform/web/openapi.md` (the rule→code table, `x-codes`, and "The clients": `codeOf` and `fieldsOf`).

On `cellar/catalogue` today, against the generated `AddWineBody`: a vintage of 1799 gives `cellar.vintage.too_short`, 0 units gives `listing.offer.units.required`, and a `name.pt` of 121 characters gives `request.field.malformed`.

- **Number minimums**, `mutator/src/code-of.ts`: `ruleOf` reads a `too_small` on a number (Zod's `origin` `number` or `bigint`) as `too_small`, so `codesOf` maps it to the schema's `x-codes` (`cellar.vintage.invalid`, `listing.offer.units_invalid`, `listing.quantity.invalid`, `cellar.alcohol.invalid`), or else to `<schema>.too_small`. A `too_small` on text or a list keeps today's reading: `required` at a minimum of 1, else `too_short`.
- **Translated texts**, `scripts/extras.ts`: `valueTypesIn` follows a map's `additionalProperties` to its value type. In `fieldsOf` the map's key is written `*`, meaning any language (agreed): `fieldsOf.AddWineBody["name.*"]` is `listing.name`, `["offers[].label.*"]` is `listing.label`. One entry covers every language, so a new language needs nothing here.
- **`codeOf`** builds an issue's key one segment at a time: a key that's a field of the body stays as it is, and any other becomes `*`. So `name.pt` finds `name.*`. That works whether the map is nullable or not: Zod reports the value's issue at `name.pt` either way.
- **Tests**, `test/mutator.test.ts`, against `app.schemas.AddWineBody`: vintage 1799, units 0, volume 0, alcohol -1 and 251; `name.pt` and `notes.en` too long, an offer's `label.pt` too long. A non-nullable map and a number minimum without `x-codes` (`<schema>.too_small`) are checked through `codeLookup` with small hand-made Zod schemas, since no request has either yet. `test/clients.test.ts` checks `fieldsOf.AddWineBody`.
- **Docs**: `openapi.md`, on `fieldsOf`: `*` stands for any key of a map, beside `[]` for an array's index. Also, below the rule→code table, which list rows the clients read.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: one `fieldsOf` entry for any language (`name.*`), not one per language, so adding a language is easy. The language stays in the field (`name.pt`), not in the code: the API answers `listing.name.too_long` on `name.pt`.
- Orval writes `AddWineBody`'s nullable maps as `.nullish()`, not as a union, so Zod reports a value's issue at `name.pt` directly. A `Change` that can clear a map (`oneOf` the map and `null`, as `ChangeWineBody` will be) is a union, but Zod 4 also reports a too-long value there at `name.pt` itself, not as an `invalid_union`.
- From a fresh review: `codeOf` first swapped only the path's last key for `*`, which misses a map of lists or of objects (`lists.*[]`, `objects.*.text`). It now matches a map's key anywhere in the path: each key that's a field of the body stays as it is, and any other becomes `*`. So a field named like a language still wins, and an issue on the map itself (`name: "Vinho"`) stays `request.field.malformed`. No request has such a map yet, so a test checks it with a hand-made schema. A body that is itself a map is written `*`, not `.*`.
- `openapi.md` said the clients don't read the list rows of the rule→code table. In fact `codeOf` already gives a list's `minItems: 1` as `required`; only `duplicate` is missing, since Orval's Zod doesn't check `uniqueItems`. The sentence now says so (asked for in review). Seen, not changed: the client takes any string as a translated text's key, while the API refuses one that isn't a language with `language.invalid`; a form never sends one.
- Before this change, an alcohol of -1 already gave `cellar.alcohol.invalid`, by chance: a `minimum` of 0 read as `required`, which addWine doesn't answer, so the `invalid` code took over. It's tested now all the same.
- The new tests fail on the old code: 9 of them, every one but alcohol.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/72
<!-- SECTION:FINAL_SUMMARY:END -->
