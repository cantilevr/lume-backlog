---
id: LUME-328
title: 'cellar: the agent adds and changes a wine'
status: In Progress
assignee: []
created_date: '2026-12-18T23:02:02Z'
updated_date: '2026-12-21T15:37:00Z'
labels:
  - agents
  - cellar
milestone: m-4
dependencies:
  - LUME-324
  - LUME-326
type: feature
project: lume-api
ordinal: 273000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Agents, The agent keeps the catalogue.

Built from cellar `mcp.md` (`cellar_add_wine`, `cellar_change_wine`, `ChangeWineInput`, safe to
repeat, the descriptions), `patterns/agents.md` (Repeating a call). The sequence is platform `mcp.md`'s,
A call.

The class diagram it carries:

```mermaid
classDiagram
  class CellarTools {
    +cellar_add_wine
    +cellar_change_wine
  }
  class ChangeWineInput {
    +UUID wineId
    +ChangeWineRequest wine
  }
  class CellarPermissions {
    WINES_ADD  open to agents
    WINES_CHANGE  open to agents
  }
  CellarTools ..> AddWineRequest
  CellarTools ..> ChangeWineInput
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An agent adds a wine as a draft and changes one with the version it read, answering what the endpoints answer, refusals as tool errors with the same codes
- [ ] #2 A change with a stale version is refused `conflict.stale`; adding a wine the account has is refused `cellar.wine.duplicate`, naming it
- [ ] #3 `cellar_change_wine` is marked idempotent and `cellar_add_wine` isn't
- [ ] #4 The change is recorded as the person, through the agent's connection
- [ ] #5 Each tool's description says what a repeat means: a stale version, read the wine again; a duplicate, the wine is already there; and that photos and technical sheets stay in Console
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From cellar `mcp.md` (`cellar_add_wine`, `cellar_change_wine`, `ChangeWineInput`, safe to repeat, the descriptions), `patterns/agents.md` (A module's tools, Repeating a call) and platform `mcp/mcp.md` (A call, Schemas).

Branched from `lume-326/refuse-duplicate-wines`, which this task depends on: until #142 merges into `cellar/agents`, this pull request also shows its commits.

- **`CellarPermissions.agents`** gains `WINES_ADD` and `WINES_CHANGE`.
- **`AddWineTool`** (`cellar_add_wine`): input `AddWineRequest` itself, output `WineResponse`, sends `AddWine.Command`, no hints. Builds facts and listing with `WineForm` through `Fields`, as `WineController.addWine`.
- **`ChangeWineInput`** (`wineId`, `wine: ChangeWineRequest`) and **`ChangeWineTool`** (`cellar_change_wine`): output `WineResponse`, sends `ChangeWine.Command`, `idempotent`. Builds as `WineController.changeWine`; every `request.invalid` field, the form's and the service's, is named under `wine.` (agreed with the user), as Jackson already names a malformed one.
- **Descriptions**: what each does, the shared `WINE_TERMS`, and what a repeat means: add, a duplicate is refused `cellar.wine.duplicate` naming the wine already there, so after a failed or timed-out add look in the catalogue first; change, the whole wine with the `version` read, a stale version means read it again; photos and technical sheets stay in Console.
- **`mcp-tools.json`** regenerated with `-PwriteMcpTools`.
- **Tests** `AddWineToolTest`, `ChangeWineToolTest` through `McpTest`: listing with schemas, description and hints; the answer equals the endpoint's `GET`; the command logged as kind agent, with the person and the connection; refusals as tool errors (duplicate with `wine`, `conflict.stale`, `cellar.wine.not_found`, a field refusal under `wine.`, `product.off`). `CellarPermissionsTest` and `GetAccountToolTest` follow the new agent permissions.
- **Docs**: cellar `mcp.md`, `application.md` (if needed), `use-cases/add-wine.md` and `change-wine.md` ("open to agents", a "The tool" section), README, account `mcp.md`'s permissions.
<!-- SECTION:PLAN:END -->
