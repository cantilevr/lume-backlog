---
id: LUME-326
title: 'cellar: a duplicate wine is refused'
status: In Progress
assignee: []
created_date: '2026-12-18T23:01:57Z'
updated_date: '2026-12-21T15:05:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From cellar `application.md` (`SameWines`, "A wine the same as another of the account's is refused"), `use-cases/add-wine.md` and `use-cases/change-wine.md` (`cellar.wine.duplicate`, their flows), `web.md` (`@Refuses`) and `domain.md` (`WineIdentity`).

- **`CellarErrors.WINE_DUPLICATE`** = `cellar.wine.duplicate`, refused with `wine`, the other wine's id.
- **`SameWines`** (`@Component`, in `application/service`, no transaction of its own):
  - `lock(account)`: `TransactionLocks.lock(LockSpace.WINE_IDENTITY, account)`.
  - `check(account, identity, except)`: nothing for a wine with no identity; else `WineRepository.findSame(account, producer, vintage, except)`, their names through `ListingApi.getAll`, and `Refused(WINE_DUPLICATE, wine = id)` for the first, in `findSame`'s order, whose `WineIdentity` is `sameAs` this one's. `grapesAlike` is left to LUME-331.
- **`WineStore.add`**: after `WineOffers.check`, `lock` then `check(identity of facts and the name's texts, except none)`, before `listings.create`.
- **`WineStore.change`**: after `changeFacts` (so `cellar.wine.incomplete` comes first, as the flow has it), `lock` then `check(identity of the incoming facts and name, except this wine)`, before `listings.change`.
- **Web**: `cellar.wine.duplicate` joins `@Refuses` on add and change.
- **Tests** in `AddWineTest` and `ChangeWineTest`: refused with the other's id and nothing saved; a change keeping the wine as it was passes; no producer or no name never refused; two adds at once, through a fixture holding a real add's transaction open, save one and refuse the other, while another account's add doesn't wait. Web tests for the 422 body.
- **Docs**: `application.md`'s `SameWines` loses nothing (it already describes this); `testing.md` gains the fixture. Anything found to differ is asked.
<!-- SECTION:PLAN:END -->
