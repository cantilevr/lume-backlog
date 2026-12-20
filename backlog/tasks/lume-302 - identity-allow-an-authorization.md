---
id: LUME-302
title: 'identity: allow an authorization'
status: Done
assignee: []
created_date: '2026-12-18T23:00:47Z'
updated_date: '2026-12-20T10:14:00Z'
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
- [x] #1 An owner allowing a pending authorization in their account opens a connection for them, the client and the account, saves the client, and answers 201 with `redirectTo`: the redirect URI with a one-use code valid a minute, the `state` and `iss`
- [x] #2 Someone who doesn't hold `identity:agents:connect` there is refused; an expired or answered authorization is refused as when reading it
- [x] #3 Sent again with the same `Idempotency-Key`, it answers the same address, with the same code
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Domain: `Authorization.approve(connection, codeHash, now)` takes a pending authorization only (`checkPending`, as deny) and records its `Approval`: the connection, the code's hash, and `codeExpiresAt` a minute on (`CODE_LIFETIME`). `OAuthClient.use(now)` records `lastUsedAt`.
- Application: `IdentityPermissions.AGENTS_CONNECT` (`identity:agents:connect`) among `roles`, so `OWNER` grants it; `agents` stays empty.
- `AuthorizationStore.approve(@InAccount account, id, person)` locks the authorization (404 `identity.authorization.not_found` when none), lets the domain approve it, saves the client (`upsertDocument` of the client built from the authorization's document, or `lockByClientId` for a registered one), `use(now)` and `update` it, opens the `Connection` with the authorization's redirect URI and inserts it in the account, makes a new `Token` for the code and updates the authorization with its hash. Answers `Approved(connection, code, authorization)`.
- `AllowAuthorization` (`CommandUseCase`, `AGENTS_CONNECT`), its `Command(account, authorization, person) : ForAccount`, answering `AllowedAuthorization(connection, redirectTo)`: the redirect URI with `code`, `state` when there is one, and `iss`.
- Web: `POST /accounts/{accountId}/identity/agents` on `AgentController`, `AllowAuthorizationRequest(authorization)`, 201 with `RedirectResponse`; `@Sends`, `@Refuses`; the person is the caller's. An authorization that isn't a UUID is 404, as on the other two endpoints. `openapi.json` regenerated.
- Tests: domain (`approve`, `use`), `AllowAuthorizationTest` (connection, client saved for both kinds, code valid a minute, redirectTo, refusals, the same key answering the same address), the web test (201, 401, 403 for someone without the permission, 404, the idempotent replay), permissions.
- Docs: `allow-authorization.md`, `application.md`, `domain.md`, `web.md` as they need to match.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: a registered client is locked, with a new `OAuthClientRepository.lockByClientId`, not read with `findByClientId`. Two approvals of the same registered client at once would otherwise fail one version check with a 500. A document's client needs no lock: `upsertDocument` already locks its row. `application.md`, `persistence.md` and `allow-authorization.md` say so.
- After review: `approve` reads the clock only once both locks are held (the authorization's, then the client's). The domain's `approve` refuses one that isn't pending, and the refusal rolls back the client the upsert saved. `application.md` and the sequence in `allow-authorization.md` say so. `AgentController` has its own `signedInPerson()`.
- A document's client is built with `OAuthClient.fromDocument(..., document.fetchedAt)`, so it is saved as it was fetched at the start, and `use(now)` then sets `lastUsedAt`. An already-saved client keeps its id through the upsert's conflict. `application.md` says so.
- Agreed with the user, after review: `upsertDocument` never moves a document backwards. It updates only when the saved `fetched_at` is older, and otherwise answers the saved row, which the conflict has locked. `persistence.md` says so.
- Agreed with the user, after review, and left as is: an authorization keeps the redirect URI it started with, even if a newer copy of its client's document, saved before it's allowed, no longer lists it. The URI was valid at the start, the authorization lives 10 minutes, and the code still needs the agent's PKCE verifier.
- A registered client that the authorization names but `oauth_client` lacks fails loudly (`checkNotNull`). Today nothing deletes a client, and the sweep that will (LUME-318) deletes only unused ones.
- An `authorization` that isn't a UUID is 404 `identity.authorization.not_found`, as for get and deny. `allow-authorization.md`'s Refusals table says so.
- `AgentBuilder.aPendingAuthorization` takes `fetched`, to start one for a document client the resolver just fetched and hasn't saved, the real way. `testing.md` says so.
- An owner's account `permissions` now include `identity:agents:connect` (a role permission, granted by `OWNER`); `ListMyAccountsTest` expects it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/122
<!-- SECTION:FINAL_SUMMARY:END -->
