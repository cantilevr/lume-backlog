---
id: LUME-308
title: 'account: the agent reads its account'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:04Z'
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
