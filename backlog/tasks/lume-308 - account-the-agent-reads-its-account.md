---
id: LUME-308
title: 'account: the agent reads its account'
status: Done
assignee: []
created_date: '2026-12-18T23:01:04Z'
updated_date: '2026-12-21T00:48:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-307
  - LUME-305
type: feature
project: lume-api
ordinal: 253000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from account `mcp.md` (`AccountTools`, `account_get_account`), `application.md` (`ACCOUNTS_VIEW`
open to agents), `README.md`. The first real tool, so it checks what the chain (LUME-304), the gate
(LUME-305), the server (LUME-306) and the schemas (LUME-307) do together. The endpoint's own refusals follow, through
this tool (LUME-309).

The sequence is `mcp.md`'s, A call.

The class diagram it carries:

```mermaid
classDiagram
  class AccountTools {
    <<component>>
    +account_get_account
  }
  class AccountPermissions {
    <<enumeration>>
    ACCOUNTS_VIEW  open to agents
  }
  AccountTools ..|> ToolDeclarations
  AccountTools ..> NoInput
  AccountTools ..> GetAccount_Query
  AccountTools ..> AccountResponse
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 With a live access token, `tools/list` answers with no session, marked private to the caller for 5 minutes, and lists `account_get_account`, read-only, its schemas reading as `GET /accounts/{accountId}`'s in `openapi.json`
- [x] #2 `account_get_account` answers the agent's account as that endpoint does: its name, languages and products, and as `permissions` only those open to agents that the person's role grants
- [x] #3 The call runs as the agent, through the dispatcher under a fresh command id
- [x] #4 An agent whose person no longer holds `identity:agents:connect` there gets `access.denied`, as a tool error carrying the problem; no tool changes the account's details, languages or address
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `account/mcp.md`, `account/application.md`, `account/README.md` (For agents), `patterns/agents.md` and `platform/mcp/mcp.md`.

- **`AccountPermissions.agents = setOf(ACCOUNTS_VIEW)`**, so `ToolRegistry` accepts a tool sending `GetAccount.Query`. `AccountPermissionsTest` checks the `agents` list.
- **`GetAccountTool`** (`account/internal/adapter/mcp/`, a component; first planned as `AccountTools` implementing `ToolDeclarations`, see the notes): `account_get_account`, input `NoInput`, output `typeOf<AccountResponse>()`, `sends = GetAccount.Query::class`, `ToolHints(readOnly = true)`, the description from `mcp.md`. It asks `GetAccount.Query` with the `AgentActor`'s account through the `Dispatcher` and answers `AccountResponse.of(view)`, as the controller does.
- **`mcp-tools.json`**, regenerated with `-PwriteMcpTools`: `account_get_account`'s input (`NoInput`) and output (`AccountResponse`, with its `$defs`).
- **`ToolSchemasTest`**: a tool whose output is a response type in the spec has that response's properties and rules, as the input check does for requests. This is how AC #1's "schemas reading as `GET /accounts/{accountId}`'s" is held, for this tool and every one after it.
- **`GetAccountToolTest`** (through `McpTest`, with a real agent from `identity`'s `AgentBuilder`):
  - `tools/list` with the agent's token: no session, `cacheScope` private, `ttlMs` 300000, `account_get_account` listed read-only, with its committed schemas.
  - the call answers what `GET /accounts/{accountId}` answers for the same account, except `permissions`: only `account:accounts:view`, the agent's, not the owner's whole role.
  - the call's request line carries the agent as actor.
  - once the person's membership is removed, the call is a tool error `access.denied`, 403; and `tools/list` holds no other `account` tool.
- **Docs**: `account/mcp.md`, `get-account.md`, `platform/mcp/mcp.md`, `platform/testing/testing.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **The tool's title is "Read the account".** `account/mcp.md` gave only the description; the title is now written there too.
- **The output check is generic** (`ToolSchemasTest`, "a tool whose output is a response has that response's properties and rules"), sharing one helper with the input check. It covers an output whose type is named as a component in the spec. A page isn't (`PageResponse<WineResponse>` is the spec's `WineResponsePage`), so LUME-324's `cellar_list_wines` will need that mapping if its output is to be checked the same way; `platform/mcp/mcp.md` says so.
- **A query's command id isn't observable** from outside: the dispatcher logs a `command_id` only for commands. AC #3's fresh command id is `ToolCalls`', shared by every tool, and held by `McpEndpointTest`'s "runs each call under a fresh UUIDv7 command id". For this tool, the request line shows the agent as the actor, and the `access.denied` refusal shows the call goes through the dispatcher's gate.
- **`McpTest.committed(tool, part)`**, moved from `McpEndpointTest`, so a module's tool test reads a tool's committed schemas as the endpoint's does.
- **`McpEndpointTest`'s exact lists now include `"account_get_account"`**, as a string: `account`'s tools are listed to every agent, and `identity`'s tests import nothing of `account`'s internals.
- **`get-account.md`** gains "The tool", "open to agents" under Who, and the agent's refusal (its person no longer holds `identity:agents:connect`).
- **One class per tool** (agreed with the user after the first review): a module's tools grouped in one `<Module>Tools` bean would grow to 9 lambdas and their descriptions in `cellar`. So `ToolDeclarations` is gone; `ToolDefinition` is abstract, each tool a bean extending it, named after its use case (`GetAccountTool`), with its name and description as literals in its constructor, overriding `run`. Tests spell tool names out as strings, as endpoint tests spell paths (the user's call: no `NAME` constants). `ToolRegistry` collects the `ToolDefinition` beans. The base keeps the name `ToolDefinition` rather than `Tool`, since `McpConfig` already uses the SDK's `Tool`. The fixture tools are one class each too (`AddWidgetTool`, `AddWineTool`, `BreakWidgetTool`, `WaitWidgetTool`), imported by `TestTools`; `ToolSchemasTest` creates them from that `@Import`, so they're listed once. `patterns/agents.md`, `patterns/modules.md`, `modules/README.md`, `platform/README.md`, `platform/mcp/mcp.md`, `platform/testing/testing.md`, and `cellar`'s `mcp.md`, `testing.md` and `add-wines.md` say so.
- **Review:** settled with a fresh-context reviewer in two rounds; the fixes are in their own commits.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/130
<!-- SECTION:FINAL_SUMMARY:END -->
