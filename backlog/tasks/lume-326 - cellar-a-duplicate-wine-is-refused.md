---
id: LUME-326
title: 'cellar: a duplicate wine is refused'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:57Z'
labels:
  - cellar
  - console
milestone: m-4
dependencies:
  - LUME-325
type: feature
project: lume-api
ordinal: 271000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Agents, A duplicate wine is refused, in Console and from an agent.

Built from cellar `application.md` (`SameWines`, `lock`, `check`, the rule in `add` and `change`),
`use-cases/add-wine.md` and `use-cases/change-wine.md` (`cellar.wine.duplicate`, their sequences),
`web.md` (`@Refuses`).

The class diagram it carries:

```mermaid
classDiagram
  class SameWines {
    <<service>>
    +lock(account)
    +check(account, identity, except)
  }
  class WineStore {
    +add(...)
    +change(...)
  }
  class CellarErrors {
    WINE_DUPLICATE  wine
  }
  WineStore --> SameWines
  SameWines --> SameWineRepository
  SameWines ..> TransactionLocks : WINE_IDENTITY
  SameWines ..> ListingApi : getAll
```

The sequences are `add-wine.md`'s and `change-wine.md`'s.

Docs to update: doc-4, Catalogue: the same wine can't be added twice.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Adding a wine the account already has is 422 `cellar.wine.duplicate`, with `wine`, the other's id, and saves nothing
- [ ] #2 A change that makes a wine another's twin is refused the same way; one that keeps it as it was passes
- [ ] #3 Two adds of the same wine at once save one and refuse the other; another account adding it doesn't wait
- [ ] #4 A wine with no producer or no name is never refused as a duplicate
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
