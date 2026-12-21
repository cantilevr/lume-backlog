---
id: LUME-325
title: 'cellar: telling two wines apart'
status: Done
assignee: []
created_date: '2026-12-18T23:01:54Z'
updated_date: '2026-12-21T15:03:00Z'
labels:
  - cellar
milestone: m-4
dependencies:
  - LUME-324
type: feature
project: lume-api
ordinal: 270000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Agents, A duplicate wine is refused, in Console and from an agent.

Built from cellar `domain.md` (`WineIdentity`, `sameAs`), `persistence.md` (`SameWineRepository`,
`findSame`, the `wine_same` index; `grapesAlike` comes with add wines, LUME-331), `patterns/modules.md` (the `findSame` exception),
`modules/platform/command/command-log.md` (`LockSpace.WINE_IDENTITY`).

The class diagram it carries:

```mermaid
classDiagram
  class WineIdentity {
    +of(facts, names)$ WineIdentity?
    +sameAs(other) Boolean
  }
  class SameWineRepository {
    <<interface>>
    +findSame(account, producer, vintage, except) List~ListingId~
  }
  class JooqSameWineRepository
  class LockSpace {
    <<enum>>
    WINE_IDENTITY(2)
  }
  WineIdentity ..> WineFacts
  JooqSameWineRepository ..|> SameWineRepository
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A wine with no producer or no name has no identity; two wines are the same when their producer and vintage match (or both have none) and their names share a text in any language, case and accents ignored
- [x] #2 A wine is never its own twin, and wines of another account are never its twins
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From cellar `domain.md` (Two wines are the same wine), `persistence.md` (`SameWineRepository`, `cellar.wine`'s `wine_same` index), `patterns/modules.md` (the `findSame` exception) and `platform/command/command-log.md` (Locks).

- **Domain**: `WineIdentity(producer, vintage, names)`, with `of(facts, names)` answering none for a wine with no producer or no name, the producer and each name `folded()`; `sameAs(other)` when the producers are equal, the vintages equal (both none counts) and the names share a text. Tested in `WineIdentityTest`.
- **Port and adapter**: `WineRepository.findSame(account, producer, vintage, except)`, in `JooqWineRepository`: the account's wines whose producer equals it in `cellar.pt_primary` and whose vintage `is not distinct from` it, leaving out `except`, in the list's order. `grapesAlike` is left to LUME-331.
- **Migration** `V3__index_the_same_wine.sql`: the index `wine_same` on `(account_id, producer collate cellar.pt_primary, vintage)`; jOOQ regenerated.
- **Lock**: `LockSpace.WINE_IDENTITY(2)`. Nothing takes it yet: LUME-326 does.
- **Docs**: `patterns/modules.md` stops saying a Konsist rule names `findSame` (agreed: no rule checks that commands only load and save). `persistence.md`'s list of what exists gains `findSame`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- No Konsist rule checks that commands only load and save, so `patterns/modules.md`'s "A Konsist rule names it" was dropped rather than a rule written (agreed with the user). The paragraph's following sentence was reworded so "It" no longer reads as `findSame`.
- `WineIdentity` doesn't trim the names: `listing`'s `TranslatedText` already trims them and drops blank ones, so a name is never blank.
- `findSame` orders by region, then id: with the producer and vintage fixed, that is the list's order.
- `findSame` was first a port of its own, `SameWineRepository`, as the docs had it, because `WineRepository` was at detekt's `TooManyFunctions` limit. Agreed with the user: detekt now ignores private functions (`ignorePrivate: true`) and allows 20 per interface, so `findSame` is `WineRepository`'s, and `grapesAlike` will be too. `docs/conventions.md` and cellar's `application.md`, `persistence.md`, `add-wine.md` and `patterns/modules.md` follow; `SellerRepository` stays apart as the one read across accounts.
- The collation's name, `pt_primary`, is left alone: DRAFT-17 renames it to a neutral one.
- Postgres can't use `wine_same`'s `vintage` for `is not distinct from`, but `(account_id, producer)` narrows the scan to a handful of rows.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/141
<!-- SECTION:FINAL_SUMMARY:END -->
