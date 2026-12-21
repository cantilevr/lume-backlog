---
id: LUME-331
title: 'cellar: add up to 50 wines'
status: Done
assignee: []
created_date: '2026-12-18T23:02:11Z'
updated_date: '2026-12-21T17:24:00Z'
labels:
  - agents
  - cellar
milestone: m-4
dependencies:
  - LUME-329
  - LUME-330
type: feature
project: lume-api
ordinal: 276000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Agents, The agent keeps the catalogue.

Built from cellar `use-cases/add-wines.md`, `application.md` (`addAll`, its check then its write,
`AddOutcome`, `SameWines.grapesAlike`), `persistence.md` (`SameWineRepository.grapesAlike`),
`testing.md` (Add wines' tests). Tested through `UseCaseTest`, sent by an `AgentActor`. Events aren't
streamed yet, so "no refused wine's event reaches the stream" is checked as no refused wine's event
being published.

The class diagram it carries:

```mermaid
classDiagram
  class AddWines {
    <<CommandUseCase>>
    +permission WINES_ADD
    +execute(Command) List~AddWineResult~
  }
  class AddWines_Command {
    +AccountId account
    +List~NewWine~ wines
    +List~RefusedWine~ refused
  }
  class AddWineResult {
    <<sealed>>
    +Int index
  }
  class AddedWine {
    +WineView wine
  }
  class RefusedWine {
    +Refusal refusal
  }
  class WineStore {
    +addAll(@InAccount account, wines) List~AddOutcome~
  }
  class AddOutcome {
    <<sealed>>
  }
  AddWines ..> AddWines_Command
  AddWines --> WineStore : addAll
  AddWineResult <|-- AddedWine
  AddWineResult <|-- RefusedWine
  WineStore ..> AddOutcome
  WineStore --> SameWines
  SameWines ..> SameWineRepository : grapesAlike
  WineStore ..> ListingApi : check, then create
```

The sequence is `add-wines.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Add wines adds 1 to 50 wines as drafts, answering one result per wine in the order sent: the wine added, or the problem adding it alone would have answered
- [x] #2 A wine the account has, or the same as one earlier in the call, is refused `cellar.wine.duplicate` with `wine` or `index`; a wine with two grapes the database holds equal is refused `cellar.grapes.duplicate`; the others are still added
- [x] #3 A refused wine writes nothing, and its event isn't published; a refusal while writing fails the whole command with nothing saved
- [x] #4 No wines refuses the whole call as `cellar.wines.required`, and over 50 as `cellar.wines.too_many`, `max` 50
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From cellar `use-cases/add-wines.md`, `application.md` (`addAll`), `persistence.md` (`grapesAlike`) and `testing.md`.

- `CellarErrors`: `WINES_REQUIRED`, `WINES_TOO_MANY`.
- `WineRepository.grapesAlike(account, grapes)`, in `JooqWineRepository`: `select count(distinct g collate cellar.pt_primary) from unnest(?) g` below the number of grapes; `SameWines.grapesAlike` calls it.
- `WineStore.addAll(account, wines)`: one transaction; reads the languages and takes the lock once; checks each `NewWine` in `add`'s order, each refusal a `NotAdded(index, refusal)`; then writes the passed ones in order, as `add` does, each an `Added(index, record)`. A refusal while writing is rethrown as a bug (`IllegalStateException`, the refusal its cause), so nothing is saved and nothing is stored as the answer.
- `NewWine(index, facts, listing)`, `AddOutcome` (`Added`, `NotAdded`).
- `AddWines` command use case, `WINES_ADD`: `Command(account, wines, refused)`; refuses no wine as `cellar.wines.required` and over 50 as `cellar.wines.too_many` (`max` 50), both `request.invalid` on `wines`; answers one `AddWineResult` per wine in index order: `AddedWine(index, WineView.from(record, null))` or `RefusedWine(index, refusal)`, `listing`'s field names mapped by `ListingFields`.
- `RefusedWine` reads and writes its refusal as platform's `CommandJson.StoredRefusal`, so the command hashes and its result replays.
- `AddWinesTest` through `UseCaseTest`, sent by an `AgentActor` of a real connection.
- Docs: `add-wines.md`, `application.md`, `persistence.md`, `testing.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: a refusal while writing is rethrown as a bug (`IllegalStateException`, the refusal its cause), so the command log leaves the call running rather than storing the refusal as its answer.
- Agreed: `RefusedWine`'s refusal goes to JSON as `CommandJson.StoredRefusal`.
- `AddWineResult` is stored with `JsonTypeInfo.Id.DEDUCTION`: the result list is written type-erased, so a named type id is never written; the two results are told apart by their fields (`wine`, `refusal`).
- `NewWine` carries its `index`, its place in the call, since the form's refusals are taken out before the store.
- Check order: `application.md`'s list (offers, listing, grapes, duplicates) contradicted "in the same order as adding it alone". The acceptance criterion settles it, so `addAll` checks as `add` does: offers, the duplicate check (the account's, then the earlier wines in the call), the listing, then the grapes. The list and the sequence diagram are corrected. A test pins it.
- `SameWines.grapesAlike` asks the database only for two grapes or more.
- A refusal while writing is forced by `WineRows.refusingGrape`, a trigger on `cellar.wine_grape` created as the database owner that raises `wine_grape_grape_key`'s violation for one marker grape. The repo has no mocking library, and this runs the real write path.
- `WineAdded` has no listener, so a rolled-back command leaves no publication row. "No refused wine's event" is checked with `ApplicationEvents` on the committed call.
- For LUME-332: `testing.md`'s tool-test paragraph will need `AddWinesToolTest`'s own cases (form refusals, `Problems.of`).

### Open for you: two producers alike only in the collation, within one call

Against the account's wines, the producer is compared by `findSame` in `cellar.pt_primary` ("Weiß" = "Weiss"). Within the call, it is compared by `WineIdentity.sameAs`, with `folded()` ("Weiß" ≠ "Weiss"), as `add-wines.md` prescribes. So one call with "Weißwein" and "Weisswein", same vintage and name, adds both, while two separate calls would refuse the second. This PR follows the docs. The reviewer and I agree it's a design question for you: keep it, or compare producers within the call as the collation does.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/146
<!-- SECTION:FINAL_SUMMARY:END -->
