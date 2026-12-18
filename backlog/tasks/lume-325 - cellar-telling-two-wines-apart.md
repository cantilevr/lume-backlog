---
id: LUME-325
title: 'cellar: telling two wines apart'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:54Z'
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
- [ ] #1 A wine with no producer or no name has no identity; two wines are the same when their producer and vintage match (or both have none) and their names share a text in any language, case and accents ignored
- [ ] #2 A wine is never its own twin, and wines of another account are never its twins
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
