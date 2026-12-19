---
id: LUME-293
title: 'identity: authorizations, their domain and table'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:22Z'
updated_date: '2026-12-19T01:47:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-292
type: feature
project: lume-api
ordinal: 238000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `domain.md` (`Authorization`, `AuthorizationId`, `ClientDocument`, `CodeChallenge`,
`CodeVerifier`), `persistence.md` (`oauth_authorization`, outside any account, in its own migration
after the clients'). Of `AuthorizationRepository` it builds `find`, `lock`, `findByCodeHash`,
`lockByCodeHash`, `insert` and `update`; `deleteDead` comes with Delete dead OAuth data (LUME-318).

The class diagram it carries:

```mermaid
classDiagram
  class Authorization {
    +AuthorizationId id
    +start(client, redirectUri, challenge, state, now)$ Authorization
    +isPending(now) Boolean
  }
  class AuthorizationId {
    <<value class>>
    +UUID value
  }
  class ClientDocument
  class CodeChallenge
  class CodeVerifier {
    +meets(challenge) Boolean
  }
  class AuthorizationRepository {
    <<interface>>
    +find(id) Authorization?
    +lock(id) Authorization?
    +findByCodeHash(hash) Authorization?
    +lockByCodeHash(hash) Authorization?
    +insert(authorization)
    +update(authorization) Boolean
  }
  Authorization --> AuthorizationId
  Authorization --> ClientDocument
  Authorization --> CodeChallenge
  AuthorizationRepository ..> Authorization
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An authorization is pending for 10 minutes from its start
- [ ] #2 Only an S256 challenge is kept, and a verifier meets it only when its SHA-256, base64url, is the challenge
- [ ] #3 Authorizations are saved and read outside any account, by id or by their code's hash
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `domain.md` (OAuth), `persistence.md` (OAuth's tables, the repositories) and `testing.md` (OAuth and agents):

- Domain, in `identity/internal/core/domain/`: `Authorization` with every column of `oauth_authorization` (id, clientId, clientName, document, redirectUri, codeChallenge, state, createdAt, expiresAt, connection, codeHash, codeExpiresAt, usedAt, deniedAt, version), `start(client, document, redirectUri, challenge, state, now)`, which makes it pending for 10 minutes and keeps the client's identifier and name, and `isPending(now)`. `approve`, `deny`, `redeem` and `deadSince` come with the tasks that use them. `AuthorizationId` (UUIDv7 at its start), `ClientDocument` (redirect URIs, fetchedAt).
- `CodeChallenge.of(raw)`: S256's form only, 43 base64url characters; `verifies(verifier)`: whether the SHA-256 of the verifier's ASCII, base64url without padding, is the challenge. `CodeVerifier.of(raw)`: 43 to 128 characters of `[A-Za-z0-9-._~]`. Both refuse with `InvalidValue(identity.oauth_request.invalid, parameter)` (`OAUTH_REQUEST_INVALID` added to `IdentityErrors`). Neither prints itself.
- Migration `V7__create_oauth_authorization.sql`: the table as `persistence.md` draws it, `code_hash` unique, the checks (document's two columns both set or both empty; `connection_id`, `code_hash`, `code_expires_at` all set or all empty; `state` at most 1,000), and the two indexes; added to `TenancyRulesTest`'s tables with no account. jOOQ classes regenerated.
- `AuthorizationRepository` port and `JooqAuthorizationRepository`: `find`, `lock`, `findByCodeHash`, `lockByCodeHash`, `insert`, `update` (version-checked). `deleteDead` comes with LUME-318.
- Fixture: `AuthorizationRows`, calling the repository outside any account for its own test; `testing.md` lists it.
- Tests: `AuthorizationTest` (pending for 10 minutes), `CodeChallengeTest`, `CodeVerifierTest` (RFC 7636's appendix B example), `AuthorizationRepositoryTest`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: the code follows `domain.md`, `CodeChallenge.verifies(verifier)` and `start(client, document, …)`, not the task's diagram (`CodeVerifier.meets`).
- Agreed with the user: a malformed `code_verifier` is `identity.oauth_request.invalid` (`invalid_request`), as a malformed challenge is; `exchange-code.md`'s refusals say so.
<!-- SECTION:NOTES:END -->
