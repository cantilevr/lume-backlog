---
id: LUME-302
title: 'identity: allow an authorization'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:47Z'
updated_date: '2026-12-20T04:31:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Domain: `Authorization.approve(connection, codeHash, now)` takes a pending authorization only (`checkPending`, as deny) and records its `Approval`: the connection, the code's hash, and `codeExpiresAt` a minute on (`CODE_LIFETIME`). `OAuthClient.use(now)` records `lastUsedAt`.
- Application: `IdentityPermissions.AGENTS_CONNECT` (`identity:agents:connect`) among `roles`, so `OWNER` grants it; `agents` stays empty.
- `AuthorizationStore.approve(@InAccount account, id, person)` locks the authorization (404 `identity.authorization.not_found` when none), lets the domain approve it, saves the client (`upsertDocument` of the client built from the authorization's document, or `findByClientId` for a registered one), `use(now)` and `update` it, opens the `Connection` with the authorization's redirect URI and inserts it in the account, makes a new `Token` for the code and updates the authorization with its hash. Answers `Approved(connection, code, authorization)`.
- `AllowAuthorization` (`CommandUseCase`, `AGENTS_CONNECT`), its `Command(account, authorization, person) : ForAccount`, answering `AllowedAuthorization(connection, redirectTo)`: the redirect URI with `code`, `state` when there is one, and `iss`.
- Web: `POST /accounts/{accountId}/identity/agents` on `AgentController`, `AllowAuthorizationRequest(authorization)`, 201 with `RedirectResponse`; `@Sends`, `@Refuses`; the person is the caller's. An authorization that isn't a UUID is 404, as on the other two endpoints. `openapi.json` regenerated.
- Tests: domain (`approve`, `use`), `AllowAuthorizationTest` (connection, client saved for both kinds, code valid a minute, redirectTo, refusals, the same key answering the same address), the web test (201, 401, 403 for someone without the permission, 404, the idempotent replay), permissions.
- Docs: `allow-authorization.md`, `application.md`, `domain.md`, `web.md` as they need to match.
<!-- SECTION:PLAN:END -->
