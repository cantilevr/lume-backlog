---
id: LUME-328
title: 'cellar: the agent adds and changes a wine'
status: Done
assignee: []
created_date: '2026-12-18T23:02:02Z'
updated_date: '2026-12-21T16:10:00Z'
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
- [x] #1 An agent adds a wine as a draft and changes one with the version it read, answering what the endpoints answer, refusals as tool errors with the same codes
- [x] #2 A change with a stale version is refused `conflict.stale`; adding a wine the account has is refused `cellar.wine.duplicate`, naming it
- [x] #3 `cellar_change_wine` is marked idempotent and `cellar_add_wine` isn't
- [x] #4 The change is recorded as the person, through the agent's connection
- [x] #5 Each tool's description says what a repeat means: a stale version, read the wine again; a duplicate, the wine is already there; and that photos and technical sheets stay in Console
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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
- **The fixture tool** `cellar_add_wine` (`platform.testing.fixtures.module.AddWineTool`) becomes `cellar_add_test_wine` (`AddTestWineTool`), since the real tool takes its name and its bean name.
- **Tests** `AddWineToolTest`, `ChangeWineToolTest` through `McpTest`: listing with schemas, description and hints; the answer equals the endpoint's `GET`; the command logged as kind agent, with the person and the connection; refusals as tool errors (duplicate with `wine`, `conflict.stale`, `cellar.wine.not_found`, a field refusal under `wine.`, `product.off`). `CellarPermissionsTest` and `GetAccountToolTest` follow the new agent permissions.
- **Docs**: cellar `mcp.md`, `application.md` (if needed), `use-cases/add-wine.md` and `change-wine.md` ("open to agents", a "The tool" section), README, account `mcp.md`'s permissions.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `ChangeWineTool` names every `request.invalid` field under `wine.` (agreed with the user): it catches the `Invalid` from `WineForm` and from the use case and rethrows it with each field prefixed, through a function (`underWine`), as `ListingFields.onRequest` does, so detekt's `SwallowedException` holds. `patterns/agents.md` (Its input) and cellar `mcp.md` say so.
- The platform test fixtures already had a product tool named `cellar_add_wine`, so the app wouldn't start with two (`ToolSchemas` refuses a tool held by two `mcp-tools.json`). It's renamed `cellar_add_test_wine`, `AddTestWineTool`; `src/test/resources/mcp-tools.json`, `McpEndpointTest` and platform `testing.md` follow. `ToolRegistryTest`'s own registry keeps the name, as a value of its own.
- The command log's `name` is the use case's permission key (`cellar:wines:add`), which the tests check.
- The review's points, all agreed and fixed: the descriptions said a published wine left incomplete is unpublished (it's refused `cellar.wine.incomplete`), that only an empty field is cleared (an optional field left out is too), and that anything left out is listed in `missing` (only what publishing needs is); the stale-repeat test now repeats with other content and checks the first change stayed; the `wine.` rule is in `patterns/agents.md`.
- Left for a later task: `add-wine.md`'s "What it does" says anything left empty is listed in `missing`, which predates this task and isn't so.
- Branched from `lume-326/refuse-duplicate-wines` (#142), which this task needs; its commits show here until it merges into `cellar/agents`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/143
<!-- SECTION:FINAL_SUMMARY:END -->
