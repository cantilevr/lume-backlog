---
id: LUME-321
title: 'identity: disconnect an agent'
status: Done
assignee: []
created_date: '2026-12-18T23:01:42Z'
updated_date: '2026-12-21T13:50:00Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-320
type: feature
project: lume-api
ordinal: 266000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Agents, Agents in Settings.

Built from identity `use-cases/disconnect-agent.md`. It ends the connection with LUME-303's
`ConnectionStore.end`.

The class diagram it carries:

```mermaid
classDiagram
  class AgentController {
    +DELETE /accounts/[accountId]/identity/agents/[connectionId]
  }
  class DisconnectAgent {
    <<CommandUseCase>>
    +permission AGENTS_DISCONNECT
  }
  class DisconnectAgent_Command {
    +AccountId account
    +ConnectionId connection
  }
  DisconnectAgent ..> DisconnectAgent_Command
  DisconnectAgent --> ConnectionStore : end, DISCONNECTED
```

The sequence is `disconnect-agent.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 An owner disconnects any of the account's agents: 204, its tokens deleted, its next call and refresh refused
- [x] #2 Disconnecting one already ended answers 204 and changes nothing; an unknown one is 404 `identity.agent.not_found`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from identity `use-cases/disconnect-agent.md`, `application.md` and `web.md`.

- **Application**: `IdentityPermissions.AGENTS_DISCONNECT` goes among `roles`, so `OWNER` grants it and agents can't use it. `IdentityErrors.AGENT_NOT_FOUND` = `identity.agent.not_found`. `DisconnectAgent` is a `CommandUseCase<Command, Unit>`, and its `Command(account, connection) : ForAccount`. It calls `ConnectionStore.end(account, connection, DISCONNECTED)` and refuses with `NotFound(AGENT_NOT_FOUND)` when `end` answers false.
- **`ConnectionStore.end`** changes what its Boolean means (agreed with the user). It answers false only when there's no such connection in the account, and true when it ended the connection or the connection had already ended. Nothing else reads the result, so RevokeToken, ExchangeCode and RefreshTokens are unchanged.
- **Web**: `DELETE /accounts/{accountId}/identity/agents/{connectionId}` on `AgentController` answers 204 and `@Refuses(AGENT_NOT_FOUND)`. An id that isn't a UUID is 404, parsed the way `authorizationOf` parses one. The spec and `mcp-tools.json` are regenerated.
- **Tests**:
  - `DisconnectAgentTest`:
    - An owner disconnects another owner's agent: the connection is ended `DISCONNECTED` and its tokens are deleted.
    - Its access token no longer authenticates, and its refresh is refused.
    - An agent that has already ended keeps its end and reason.
    - An unknown id, or another account's connection, is not found.
    - A non-owner, an owner of another account and an agent are refused.
  - `DisconnectAgentWebTest`: 204, the 404 for an unknown id and for a non-UUID, and 401 without a session.
  - `IdentityPermissionsTest` and `ListMyAccountsTest` gain the new role permission.
- **Docs**:
  - `disconnect-agent.md`'s flow has the use case refuse when `end` answers false.
  - `application.md` says what `end`'s Boolean means.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The docs disagreed on a connection that doesn't exist. `disconnect-agent.md` had the store refuse with `NotFound`. `application.md` had `end` answer a Boolean, "whether it ended it". We agreed that `end` answers false only when there's no connection in the account. Nothing else reads the result, so RevokeToken, ExchangeCode and RefreshTokens keep their behaviour. Both docs now say this.
- A `connectionId` that isn't a UUID is 404, as the Refusals table says. `AgentController` now shares one `uuidOf` between the authorization id and the connection id. That's why the spec shows `connectionId` as a plain string.
- The new role permission shows in `IdentityPermissionsTest`, `ListMyAccountsTest`, `openapi.json` and `mcp-tools.json`'s permission enum.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/139
<!-- SECTION:FINAL_SUMMARY:END -->
