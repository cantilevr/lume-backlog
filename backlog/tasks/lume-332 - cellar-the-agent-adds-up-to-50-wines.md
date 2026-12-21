---
id: LUME-332
title: 'cellar: the agent adds up to 50 wines'
status: In Progress
assignee: []
created_date: '2026-12-18T23:02:14Z'
updated_date: '2026-12-21T17:51:00Z'
labels:
  - agents
  - cellar
milestone: m-4
dependencies:
  - LUME-331
type: feature
project: lume-api
ordinal: 277000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Agents, The agent keeps the catalogue.

Built from cellar `mcp.md` (`cellar_add_wines`, `AddWinesInput`, `AddWinesResponse`, its description).
The sequence is platform `mcp.md`'s, A call.

The class diagram it carries:

```mermaid
classDiagram
  class CellarTools {
    +cellar_add_wines
  }
  class AddWinesInput {
    +List~AddWineRequest~ wines
  }
  class AddWinesResponse {
    +List~AddWinesItemResponse~ results
  }
  CellarTools ..> AddWinesInput
  CellarTools ..> AddWinesResponse
  CellarTools ..> AddWines_Command
```

This task closes the slice. Once the slice lands with the "land milestone" workflow, `deliver` off
(doc-6), check, in production: Claude Code adds, changes, publishes,
unpublishes and removes wines in the test account, and adds a list of 50 at once.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `cellar_add_wines` answers one result per wine in the order sent, a wine added or its problem, as Add wines answers
- [ ] #2 No wines, or over 50, is a tool error with `cellar.wines.required` or `cellar.wines.too_many`
- [ ] #3 Its description says it adds drafts, that a wine already there is refused as a duplicate, and that photos and technical sheets stay in Console
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Add `cellar_add_wines`, `AddWinesTool`, as cellar `mcp.md` and `use-cases/add-wines.md` describe it, on the `AddWines` command LUME-331 built.

- `AddWinesInput(wines: List<AddWineRequest>)`, `AddWinesResponse(results)` and `AddWinesItemResponse(index, wine, problem)` in `adapter/mcp/`.
- `AddWinesTool` builds each wine with `WineForm` (`facts` and `listing`) through its own `Fields`; a wine whose values don't pass becomes `RefusedWine(index, Invalid)`, the rest `NewWine(index, …)`. It sends `AddWines.Command` through the dispatcher, so no wines or over 50 is refused by the command as a tool error (`cellar.wines.required`, `cellar.wines.too_many`).
- Each `AddedWine` maps to `wine`, a `WineResponse`; each `RefusedWine` to `problem`, the problem details `Problems.of` answers for it, typed against the spec's `Problem` component so the output schema describes it.
- Its description: wines are added as drafts, a wine already there (or earlier in the call) is refused as `cellar.wine.duplicate`, look with `cellar_list_wines` after a failed call, photos and technical sheets stay in Console, plus `WINE_TERMS`. Hints: not read-only, not idempotent.
- `mcp-tools.json` regenerated; `AddWinesToolTest` through the MCP endpoint, as the other tools' tests.
<!-- SECTION:PLAN:END -->
