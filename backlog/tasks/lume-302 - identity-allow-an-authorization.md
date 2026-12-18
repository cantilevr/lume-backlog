---
id: LUME-302
title: 'identity: allow an authorization'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:47Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-301
  - LUME-294
type: feature
project: lume-api
ordinal: 247000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `use-cases/allow-authorization.md`, `web.md` (`AllowAuthorizationRequest`),
`application.md` (`AuthorizationStore.approve`, `Approved`, the client saved on approval,
`AGENTS_CONNECT`).

The class diagram it carries:

```mermaid
classDiagram
  class AgentController {
    +POST /accounts/[accountId]/identity/agents
  }
  class AllowAuthorizationRequest {
    +String authorization
  }
  class AllowAuthorization {
    <<CommandUseCase>>
    +permission AGENTS_CONNECT
    +execute(Command) AllowedAuthorization
  }
  class AllowAuthorization_Command {
    +AccountId account
    +AuthorizationId authorization
    +PersonId person
  }
  class AllowedAuthorization {
    +ConnectionId connection
    +String redirectTo
  }
  class AuthorizationStore {
    +approve(@InAccount account, authorization, person) Approved
  }
  class Approved {
    +Connection connection
    +Token code
    +Authorization authorization
  }
  AgentController ..> AllowAuthorizationRequest
  AllowAuthorization ..> AllowAuthorization_Command
  AllowAuthorization ..> AllowedAuthorization
  AllowAuthorization --> AuthorizationStore
  AllowAuthorization --> OAuthIssuer
  AuthorizationStore ..> Approved
```

The sequence is `allow-authorization.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner allowing a pending authorization in their account opens a connection for them, the client and the account, saves the client, and answers 201 with `redirectTo`: the redirect URI with a one-use code valid a minute, the `state` and `iss`
- [ ] #2 Someone who doesn't hold `identity:agents:connect` there is refused; an expired or answered authorization is refused as when reading it
- [ ] #3 Sent again with the same `Idempotency-Key`, it answers the same address, with the same code
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
