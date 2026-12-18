---
id: LUME-331
title: 'cellar: add up to 50 wines'
status: To Do
assignee: []
created_date: '2026-12-18T23:02:11Z'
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
