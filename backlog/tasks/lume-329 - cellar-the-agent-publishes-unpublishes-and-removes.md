---
id: LUME-329
title: 'cellar: the agent publishes, unpublishes and removes'
status: Done
assignee: []
created_date: '2026-12-18T23:02:05Z'
updated_date: '2026-12-21T16:34:00Z'
labels:
  - agents
  - cellar
milestone: m-4
dependencies:
  - LUME-328
type: feature
project: lume-api
ordinal: 274000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Agents, The agent keeps the catalogue.

Built from cellar `mcp.md` (`cellar_publish_wine`, `cellar_unpublish_wine`, `cellar_remove_wine`,
`WineVersionInput`, the hints, the descriptions). The sequence is platform `mcp.md`'s, A call.

The class diagram it carries:

```mermaid
classDiagram
  class CellarTools {
    +cellar_publish_wine
    +cellar_unpublish_wine
    +cellar_remove_wine
  }
  class WineVersionInput {
    +UUID wineId
    +Long version
  }
  class CellarPermissions {
    WINES_PUBLISH  open to agents
    WINES_UNPUBLISH  open to agents
    WINES_REMOVE  open to agents
  }
  CellarTools ..> WineVersionInput
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 An agent publishes, unpublishes and removes a wine with the version it read, refused as the endpoints refuse
- [x] #2 Publishing and unpublishing are marked idempotent; removing is marked destructive and idempotent
- [x] #3 Photos, technical sheets and import aren't open to agents
- [x] #4 Each tool's description says what a repeat means: a stale version, read the wine again; and that photos and technical sheets stay in Console
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From cellar `mcp.md` (`cellar_publish_wine`, `cellar_unpublish_wine`, `cellar_remove_wine`, `WineVersionInput`, safe to repeat, the descriptions, what's left out), `patterns/agents.md` (A module's tools, Repeating a call) and platform `mcp/mcp.md` (A call, Schemas).

- **`CellarPermissions.agents`** gains `WINES_PUBLISH`, `WINES_UNPUBLISH` and `WINES_REMOVE`; photos, sheets and imports stay closed.
- **`WineVersionInput`** (`wineId`, `version`), shared by the three tools.
- **`PublishWineTool`** (`cellar_publish_wine`): output `WineResponse`, sends `PublishWine.Command`, `idempotent`.
- **`UnpublishWineTool`** (`cellar_unpublish_wine`): output `WineResponse`, sends `UnpublishWine.Command`, `idempotent`.
- **`RemoveWineTool`** (`cellar_remove_wine`): answers nothing, sends `RemoveWine.Command`, `destructive` and `idempotent`.
- **Descriptions**: what each does; a stale version is refused `conflict.stale`, perhaps by this very call, so read the wine again; publishing a published wine or unpublishing a draft changes nothing; once removed a repeat is `cellar.wine.not_found`; publishing an incomplete wine is refused `cellar.wine.incomplete` with `missing`; photos and technical sheets stay in Console.
- **`mcp-tools.json`** regenerated with `-PwriteMcpTools`.
- **Tests** `PublishWineToolTest`, `UnpublishWineToolTest`, `RemoveWineToolTest` through `McpTest`: listing with schemas, description and hints; the answer equals the endpoint's; the command logged as kind agent; refusals as tool errors (`conflict.stale`, `cellar.wine.not_found`, `cellar.wine.incomplete`, `product.off`). `CellarPermissionsTest` checks the agents list, photos, sheets and imports left out.
- **Docs**: use cases `publish-wine.md`, `unpublish-wine.md`, `remove-wine.md` ("open to agents", a "The tool" section); cellar `mcp.md` diagram; account `mcp.md` if it lists the permissions.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `cellar_remove_wine` answers nothing, as the endpoint's 204, but a tool's output needs an object type with a schema (`Unit` breaks `ToolSchemaGenerator`). Agreed with the user: a `data object NoOutput` in `platform/mcp`, beside `NoInput`, schema `{"type": "object"}`, answered as `{}`. `patterns/agents.md` (Its output) and platform `mcp/mcp.md` (the diagram, Schemas) say so; cellar `mcp.md`'s table says `NoOutput`, `{}` instead of "Nothing".
- No import permissions exist in the code yet, so `CellarPermissionsTest` holds the agents' set exactly: photos and sheets are out now, and an import permission added later fails it unless it's left out.
- The review's points, all agreed and fixed: remove's description said photos and sheets are "kept in Console", but they go with the wine and are swept; it read every `cellar.wine.not_found` as "already removed", though a wine never there is refused the same, so it now tells the agent to look for it with `cellar_list_wines` before telling the seller it's gone (`remove-wine.md` says so too); a re-wrap in `patterns/agents.md`.
- `GetAccountToolTest` and account `mcp.md` follow: an agent's `permissions` now include publish, unpublish and remove.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/144
<!-- SECTION:FINAL_SUMMARY:END -->
