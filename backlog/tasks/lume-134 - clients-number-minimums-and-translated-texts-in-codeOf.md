---
id: LUME-134
title: 'clients: number minimums and translated texts in codeOf'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:30Z'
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
