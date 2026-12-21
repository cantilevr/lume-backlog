---
id: LUME-320
title: 'identity: list the connected agents'
status: Done
assignee: []
created_date: '2026-12-18T23:01:39Z'
updated_date: '2026-12-21T13:29:00Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-319
type: feature
project: lume-api
ordinal: 265000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Agents, Agents in Settings.

Built from identity `use-cases/list-agents.md`, `application.md` (`ConnectionReader`, `ConnectionView`),
`web.md` (`AgentResponse`).

The class diagram it carries:

```mermaid
classDiagram
  class AgentController {
    +GET /accounts/[accountId]/identity/agents
  }
  class AgentResponse {
    +String id
    +String clientName
    +String redirectHost
    +String personId
    +String personName
    +Instant connectedAt
    +Instant lastUsedAt
  }
  class ListAgents {
    <<QueryUseCase>>
    +permission AGENTS_LIST
  }
  class ConnectionReader {
    <<ReadOnly>>
    +list(@InAccount account) List~ConnectionView~
  }
  AgentController ..> AgentResponse
  ListAgents --> ConnectionReader
```

The sequence is `list-agents.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 An owner lists the account's active connections, newest first: the agent's name, where it returns to, who connected it, when, and when it was last used
- [x] #2 Ended connections, those whose latest refresh token expired and those whose code was never exchanged aren't listed; someone without `identity:agents:list` is refused
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from identity `use-cases/list-agents.md`, `application.md`, `persistence.md`, `web.md` and `domain.md`.

- **Domain**: `OAuthToken.lastUse` (`lastUsedAt`, or `rotatedAt`, or else `createdAt`), as `domain.md` already lists it.
- **Persistence**: `ConnectionRepository.listActive(account, now)` answers `ConnectionRow`s (connection, client's name, redirect host, person's name, last use). Its query covers the account's connections that haven't ended and have an unrotated refresh token whose `expires_at` is after `now`. It joins `oauth_client` and `person`, takes last use as `max(coalesce(last_used_at, rotated_at, created_at))` over the connection's tokens, and orders newest first (`created_at desc, id desc`).
- **Application**: `IdentityPermissions.AGENTS_LIST` among `roles` (not open to agents). `ConnectionView`, and `ConnectionReader.list(@InAccount account)`, read-only, with the clock. `ListAgents` is a `QueryUseCase` whose `Query(account) : ForAccount`.
- **Web**: `GET /accounts/{accountId}/identity/agents` on `AgentController`, answering `List<AgentResponse>`. The spec is regenerated.
- **Tests**:
  - The repository test checks what is and isn't listed, the order, the names and the last use against the domain's `lastUse`.
  - `ListAgentsTest` checks the use case's variations and refuses a stranger, an owner of another account and an agent.
  - A web test checks the 200 body and the 401 without a session.
  - `IdentityPermissionsTest` checks the new role permission.
- **Docs**: `application.md` gets `-Clock clock` on `ConnectionReader`, and the use case and layer files are checked against the code.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `domain.md` already listed `OAuthToken.lastUse`, but the code didn't have it, so I added it. `listActive` repeats its rule in SQL (`coalesce(last_used_at, rotated_at, created_at)`, the latest over the connection's tokens), and `ListAgentsTest` checks the answer against the domain's `lastUse`.
- `ConnectionReader` takes the clock for `listActive(account, now)`. `application.md` now shows it.
- An active connection's refresh token expires strictly after `now`, as `OAuthToken.isLive` decides. The test covers one expiring at `now` (left out) and one a microsecond later (listed).
- Review found that the listed "last used" can move back by up to about an hour once the daily sweep deletes an access token that expired a day ago. This happens when the agent used that token but never refreshed after. It is what the docs specify, so this PR leaves it as it is. Whether to document it or keep last use on the connection is open for the user.
- The new role permission shows in `ListMyAccountsTest`, `IdentityPermissionsTest`, `openapi.json` and `mcp-tools.json`'s permission enum.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/138
<!-- SECTION:FINAL_SUMMARY:END -->
