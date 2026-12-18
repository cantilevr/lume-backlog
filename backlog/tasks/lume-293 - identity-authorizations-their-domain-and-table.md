---
id: LUME-293
title: 'identity: authorizations, their domain and table'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:22Z'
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
