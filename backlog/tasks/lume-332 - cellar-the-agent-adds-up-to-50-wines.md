---
id: LUME-332
title: 'cellar: the agent adds up to 50 wines'
status: Done
assignee: []
created_date: '2026-12-18T23:02:14Z'
updated_date: '2026-12-21T18:23:00Z'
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
- [x] #1 `cellar_add_wines` answers one result per wine in the order sent, a wine added or its problem, as Add wines answers
- [x] #2 No wines, or over 50, is a tool error with `cellar.wines.required` or `cellar.wines.too_many`
- [x] #3 Its description says it adds drafts, that a wine already there is refused as a duplicate, and that photos and technical sheets stay in Console
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `AddWinesItemResponse.problem` is `ProblemDetail`, `Problems.of(refusal).body`, so a refused wine's problem is written as a tool error's is (no `type`, `instance` null). Its schema is `@Schema(ref = "#/components/schemas/Problem")`, which `ToolSchemaGenerator` copies from the spec into the output's `$defs`, with `FieldError`.
- `wines` has `@ArraySchema(minItems = 1, maxItems = AddWines.MAX)`, so the bounds are in the input schema; the server still reads the arguments without validating them against it, so `AddWines` refuses an empty or oversized list with its codes.
- A wine that can't be read at all refuses the whole call, adding none, as agreed in review: a required field missing or a value of the wrong type as 400 `request.malformed` (`request.field.malformed` on `wines[i].<field>`), a field `AddWineRequest` doesn't have as 422 `request.invalid` (`request.field.unknown`). The arguments are read whole before the tool runs, and such a wine is the agent not following the schema, not a bad row. Values that read but break a rule, a schema limit included, are still refused per wine. The description, cellar `mcp.md` and `add-wines.md`'s Refusals table say so.
- Docs: cellar `mcp.md` (the item's `ProblemDetail`, the schema's bounds, the unreadable wine) and `use-cases/add-wines.md` (the bounds, the two whole-call refusals for an unreadable wine).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/148
<!-- SECTION:FINAL_SUMMARY:END -->
