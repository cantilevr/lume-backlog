---
id: LUME-324
title: 'cellar: the agent reads the wines'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:51Z'
labels:
  - agents
  - cellar
milestone: m-4
dependencies:
  - LUME-308
type: feature
project: lume-api
ordinal: 269000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Agents, The agent reads the catalogue.

Built from cellar `mcp.md` (`CellarTools`: `cellar_list_wines`, `cellar_get_wine`, `cellar_suggest`;
`ListWinesInput`, `GetWineInput`, `SuggestInput`; the descriptions), `application.md` (the permissions
open to agents), `patterns/agents.md`. The sequence is platform `mcp.md`'s, A call.

The class diagram it carries:

```mermaid
classDiagram
  class CellarTools {
    <<component>>
    +cellar_list_wines
    +cellar_get_wine
    +cellar_suggest
  }
  class ListWinesInput {
    +WineFiltersRequest filters
    +String? after
    +Int? limit
    +Boolean? count
  }
  class GetWineInput {
    +UUID wineId
  }
  class SuggestInput {
    +String field
    +String prefix
  }
  class CellarPermissions {
    <<enumeration>>
    WINES_LIST  open to agents
    WINES_VIEW  open to agents
  }
  CellarTools ..|> ToolDeclarations
  CellarTools ..> ListWinesInput
  CellarTools ..> GetWineInput
  CellarTools ..> SuggestInput
  ListWinesInput --> WineFiltersRequest
```

This task closes the slice. Once the slice lands with the "land milestone" workflow, `deliver` off
(doc-6), check, in production: Claude Code lists the test account's
wines.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An agent lists the wines with Wines' filters and pages, reads a wine, and gets suggestions for producer, region and grape, each answering what the endpoint answers, marked read-only
- [ ] #2 With Cellar off, Cellar's tools aren't listed, and a call is refused `product.off`
- [ ] #3 Each tool's description tells the agent what Console's screens tell the seller: drafts and publishing, names in the account's languages, alcohol in tenths, prices in cents with VAT
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
