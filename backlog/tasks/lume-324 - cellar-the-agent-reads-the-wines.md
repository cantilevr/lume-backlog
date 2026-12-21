---
id: LUME-324
title: 'cellar: the agent reads the wines'
status: Done
assignee: []
created_date: '2026-12-18T23:01:51Z'
updated_date: '2026-12-21T14:20:00Z'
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
- [x] #1 An agent lists the wines with Wines' filters and pages, reads a wine, and gets suggestions for producer, region and grape, each answering what the endpoint answers, marked read-only
- [x] #2 With Cellar off, Cellar's tools aren't listed, and a call is refused `product.off`
- [x] #3 Each tool's description tells the agent what Console's screens tell the seller: drafts and publishing, names in the account's languages, alcohol in tenths, prices in cents with VAT
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from cellar `mcp.md`, `application.md` and `web.md`, `patterns/agents.md`, and platform `mcp/mcp.md` (A call).

- **Permissions**: `CellarPermissions.agents` opens `WINES_LIST` and `WINES_VIEW` and nothing else. The other wine permissions open with their tools (LUME-328, LUME-329).
- **Tools**, one bean each in `cellar/internal/adapter/mcp/`. Each sends the endpoint's query through the `Dispatcher`, in the agent's account taken from the `AgentActor`, and answers the endpoint's response type. All three are read-only.
  - `ListWinesTool`, `cellar_list_wines`:
    - It takes `ListWinesInput(filters: WineFiltersRequest = WineFiltersRequest(), after, limit, count)`.
    - It sends `ListWines.Query` with `PageRequest.of(after, limit, count ?: false)` and `filters.query()`.
    - It answers `PageResponse<WineResponse>`.
    - `limit` carries the endpoint's minimum, maximum and default in its schema.
  - `GetWineTool`, `cellar_get_wine`: it takes `GetWineInput(wineId: UUID)`, sends `GetWine.Query` and answers `WineResponse`.
  - `SuggestTool`, `cellar_suggest`:
    - It takes `SuggestInput(field: SuggestionField, prefix: String)`.
    - `field` is read by its key through a deserializer in `adapter/mcp/` (agreed with the user), so anything but `producer`, `region` or `grape` is malformed on `field`, as on the endpoint.
    - Its schema is a string with those three values.
    - It sends `Suggest.Query` and answers `SuggestionsResponse`.
- **Descriptions**, in English, say what Console's screens tell the seller:
  - Drafts and publishing.
  - `name`, `notes` and an offer's `label` are in the account's languages, which `account_get_account` answers.
  - `alcohol` is in tenths of a percent.
  - A price is whole cents with its currency, VAT included.
  - The filters match whole values, and the pages use `after`.
- **Schemas**: `mcp-tools.json` is regenerated with `-PwriteMcpTools`.
- **Tests**: `ListWinesToolTest`, `GetWineToolTest` and `SuggestToolTest`, through `McpTest` with an agent from `aConnection(...)`:
  - `tools/list` lists each one read-only, with its committed schemas and its description.
  - Each answers what its endpoint answers the agent's person: filters and pages, one wine, and suggestions for each of the three fields.
  - Each refusal is the endpoint's, as a tool error:
    - the list: a bad `status`, and a bad `limit` or cursor;
    - getting a wine: `cellar.wine.not_found`;
    - suggestions: a bad `field`, including `PRODUCER`, and a missing `field` or `prefix`;
    - getting a wine: also a `wineId` that isn't a UUID.
  - With Cellar off, no `cellar_` tool is listed, and a call is refused with `product.off`.
  - `CellarPermissionsTest` checks the `agents` list.
- **Docs**:
  - cellar `mcp.md`: its diagram gets `SuggestInput.field: SuggestionField` and `filters` gets its default. The doc says how the field is read, and that a hidden language's text is still answered.
  - `use-cases/list-wines.md`, `get-wine.md` and `suggest.md`: "open to agents" under Who, and a "The tool" section each.
  - account `mcp.md`: with Cellar on, the agent's `permissions` now include `cellar:wines:list` and `cellar:wines:view`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: `SuggestInput.field` is a `SuggestionField`, read by its key, and not a String. `ListWinesInput.filters` is optional and defaults to no filters.
- cellar `application.md` and `README.md` list all seven wine permissions as open to agents. The user confirmed that the milestone's docs keep describing its end state. This task opens only `WINES_LIST` and `WINES_VIEW`, and LUME-328/329 open the rest with their tools.
- The inputs live in their own files, like the web adapter's request types. Single-tool inputs stay that way because shared ones such as `WineVersionInput` need their own file anyway.
- The read answers a text in a language the account has since removed: it's kept and hidden, not dropped, as `listing` keeps it. The descriptions tell the agent so, and that only the account's languages may be written. This was found in review.
- The list's description doesn't repeat what its schema says, such as the status values and the limit's range.
- `WINE_TERMS` holds the paragraph that the list and get descriptions share. `cellar_suggest` answers only names, so it leaves the paragraph out.
- Opening the two permissions shows in `account_get_account`'s answer, so `GetAccountToolTest` now expects them.
- Review: one fresh-context reviewer, two rounds, and every point is settled. One point, docs ahead of the code, went to the user, as described above.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/140
<!-- SECTION:FINAL_SUMMARY:END -->
