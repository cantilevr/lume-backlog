---
id: LUME-301
title: 'identity: read or deny an authorization'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:44Z'
labels:
  - agents
  - console
milestone: m-4
dependencies:
  - LUME-300
type: feature
project: lume-api
ordinal: 246000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `use-cases/get-authorization.md`, `use-cases/deny-authorization.md`, `web.md`
(`AgentController`, `AuthorizationResponse`, `RedirectResponse`), `application.md`
(`AuthorizationReader`, `AuthorizationView` with `clientKind`, `AuthorizationStore.deny`).

The class diagram it carries:

```mermaid
classDiagram
  class AgentController {
    +GET /identity/authorizations/[id]
    +POST /identity/authorizations/[id]/denial
  }
  class AuthorizationResponse {
    +String id
    +String clientName
    +String clientId
    +String clientKind
    +String redirectHost
    +Instant expiresAt
  }
  class RedirectResponse {
    +String redirectTo
  }
  class GetAuthorization {
    <<QueryUseCase>>
    +permission AUTHORIZATIONS_VIEW
  }
  class DenyAuthorization {
    <<CommandUseCase>>
    +permission AUTHORIZATIONS_DENY
  }
  class AuthorizationReader {
    <<ReadOnly>>
    +get(id) AuthorizationView @OutsideAccount
  }
  class AuthorizationStore {
    +deny(authorization) Authorization @OutsideAccount
  }
  AgentController ..> AuthorizationResponse
  AgentController ..> RedirectResponse
  GetAuthorization --> AuthorizationReader
  DenyAuthorization --> AuthorizationStore
```

The sequences are `get-authorization.md`'s and `deny-authorization.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A signed-in person reads a pending authorization: the client's name, id and kind, the host of its redirect URI, and when it expires
- [ ] #2 Denying it marks it denied and answers `redirectTo`: the redirect URI with `error=access_denied`, its `state` and `iss`
- [ ] #3 An unknown authorization is 404 `identity.authorization.not_found`; an expired or answered one is 422 `identity.authorization.expired` or `answered`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
