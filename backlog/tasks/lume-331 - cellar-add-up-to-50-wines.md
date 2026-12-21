---
id: LUME-331
title: 'cellar: add up to 50 wines'
status: In Progress
assignee: []
created_date: '2026-12-18T23:02:11Z'
updated_date: '2026-12-21T16:59:00Z'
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
- [ ] #1 Add wines adds 1 to 50 wines as drafts, answering one result per wine in the order sent: the wine added, or the problem adding it alone would have answered
- [ ] #2 A wine the account has, or the same as one earlier in the call, is refused `cellar.wine.duplicate` with `wine` or `index`; a wine with two grapes the database holds equal is refused `cellar.grapes.duplicate`; the others are still added
- [ ] #3 A refused wine writes nothing, and its event isn't published; a refusal while writing fails the whole command with nothing saved
- [ ] #4 No wines refuses the whole call as `cellar.wines.required`, and over 50 as `cellar.wines.too_many`, `max` 50
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From cellar `use-cases/add-wines.md`, `application.md` (`addAll`), `persistence.md` (`grapesAlike`) and `testing.md`.

- `CellarErrors`: `WINES_REQUIRED`, `WINES_TOO_MANY`.
- `WineRepository.grapesAlike(account, grapes)`, in `JooqWineRepository`: `select count(distinct g collate cellar.pt_primary) from unnest(?) g` below the number of grapes; `SameWines.grapesAlike` calls it.
- `WineStore.addAll(account, wines)`: one transaction; reads the languages and takes the lock once; checks each `NewWine` in `add`'s order (`WineOffers.check`, `ListingApi.check`, `grapesAlike` as `cellar.grapes.duplicate`, `SameWines.check`, then `WineIdentity.sameAs` against the earlier wines that passed, as `cellar.wine.duplicate` with `index`), each refusal a `NotAdded(index, refusal)`; then writes the passed ones in order, as `add` does, each an `Added(index, record)`. A refusal while writing is rethrown as a bug (`IllegalStateException`, the refusal its cause), so nothing is saved and nothing is stored as the answer.
- `NewWine(index, facts, listing)`, `AddOutcome` (`Added`, `NotAdded`).
- `AddWines` command use case, `WINES_ADD`: `Command(account, wines, refused)`; refuses no wine as `cellar.wines.required` and over 50 as `cellar.wines.too_many` (`max` 50), both `request.invalid` on `wines`; answers one `AddWineResult` per wine in index order: `AddedWine(index, WineView.from(record, null))` or `RefusedWine(index, refusal)`, `listing`'s field names mapped by `ListingFields`.
- `RefusedWine` reads and writes its refusal as platform's `CommandJson.StoredRefusal`, so the command hashes and its result replays.
- `AddWinesTest` through `UseCaseTest`, sent by an `AgentActor` of a real connection: each acceptance criterion, a retry with the same id, a refusal while writing forced through a spied `ListingApi.create`.
- Docs: `add-wines.md`, `application.md` (`NewWine`'s index, the bug on writing), `persistence.md` (`grapesAlike` exists).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: a refusal while writing is rethrown as a bug, not stored as the command's answer.
- Agreed: `RefusedWine`'s refusal goes to JSON as `CommandJson.StoredRefusal`.
<!-- SECTION:NOTES:END -->
