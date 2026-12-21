---
id: LUME-308
title: 'account: the agent reads its account'
status: In Progress
assignee: []
created_date: '2026-12-18T23:01:04Z'
updated_date: '2026-12-21T00:09:00Z'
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
- [ ] #1 With a live access token, `tools/list` answers with no session, marked private to the caller for 5 minutes, and lists `account_get_account`, read-only, its schemas reading as `GET /accounts/{accountId}`'s in `openapi.json`
- [ ] #2 `account_get_account` answers the agent's account as that endpoint does: its name, languages and products, and as `permissions` only those open to agents that the person's role grants
- [ ] #3 The call runs as the agent, through the dispatcher under a fresh command id
- [ ] #4 An agent whose person no longer holds `identity:agents:connect` there gets `access.denied`, as a tool error carrying the problem; no tool changes the account's details, languages or address
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `account/mcp.md`, `account/application.md`, `account/README.md` (For agents), `patterns/agents.md` and `platform/mcp/mcp.md`.

- **`AccountPermissions.agents = setOf(ACCOUNTS_VIEW)`**, so `ToolRegistry` accepts a tool sending `GetAccount.Query`. `AccountPermissionsTest` checks the `agents` list.
- **`AccountTools`** (`account/internal/adapter/mcp/`, a component implementing `ToolDeclarations`): one tool, `account_get_account`, input `NoInput`, output `typeOf<AccountResponse>()`, `sends = GetAccount.Query::class`, `ToolHints(readOnly = true)`, the description from `mcp.md`. It asks `GetAccount.Query` with the `AgentActor`'s account through the `Dispatcher` and answers `AccountResponse.of(view)`, as the controller does.
- **`mcp-tools.json`**, regenerated with `-PwriteMcpTools`: `account_get_account`'s input (`NoInput`) and output (`AccountResponse`, with its `$defs`).
- **`ToolSchemasTest`**: a tool whose output is a response type in the spec has that response's properties and rules, as the input check does for requests. This is how AC #1's "schemas reading as `GET /accounts/{accountId}`'s" is held, for this tool and every one after it.
- **`AccountToolsTest`** (through `McpTest`, with a real agent from `identity`'s `AgentBuilder`):
  - `tools/list` with the agent's token: no session, `cacheScope` private, `ttlMs` 300000, `account_get_account` listed read-only, with its committed schemas.
  - the call answers what `GET /accounts/{accountId}` answers for the same account, except `permissions`: only `account:accounts:view`, the agent's, not the owner's whole role.
  - the call's request line carries the agent as actor, the use case and a UUIDv7 command id.
  - once the person's membership is removed, the call is a tool error `access.denied`, 403; and `tools/list` holds no tool sending a change to the account's details, languages, logo or address.
- **Docs**: `mcp.md`'s Tests if the tests differ from what it says; `platform/mcp/mcp.md`'s Schemas for the output check.
<!-- SECTION:PLAN:END -->
