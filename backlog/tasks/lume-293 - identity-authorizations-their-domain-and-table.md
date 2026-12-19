---
id: LUME-293
title: 'identity: authorizations, their domain and table'
status: Done
assignee: []
created_date: '2026-12-18T23:00:22Z'
updated_date: '2026-12-19T02:08:00Z'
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
- [x] #1 An authorization is pending for 10 minutes from its start
- [x] #2 Only an S256 challenge is kept, and a verifier meets it only when its SHA-256, base64url, is the challenge
- [x] #3 Authorizations are saved and read outside any account, by id or by their code's hash
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `domain.md` (OAuth), `persistence.md` (OAuth's tables, the repositories) and `testing.md` (OAuth and agents):

- Domain, in `identity/internal/core/domain/`: `Authorization` (id, request, createdAt, expiresAt, approval, usedAt, deniedAt, version), with `start(request, now)`, which makes it pending for 10 minutes, and `isPending(now)`. `AuthorizationRequest` holds what the agent asked with (clientId, clientName, document, redirectUri, codeChallenge, state). `Approval` (connection, codeHash, codeExpiresAt) is what approving sets. Also `AuthorizationId` (UUIDv7 at its start) and `ClientDocument` (redirect URIs, fetchedAt). `approve`, `deny`, `redeem` and `deadSince` come with the tasks that use them.
- `CodeChallenge.of(raw)`: S256's form only, 43 base64url characters. `verifies(verifier)`: whether the SHA-256 of the verifier's ASCII, base64url without padding, is the challenge. `CodeVerifier.of(raw)`: 43 to 128 characters of `[A-Za-z0-9-._~]`. Both refuse with `InvalidValue(identity.oauth_request.invalid, parameter)`, and `OAUTH_REQUEST_INVALID` is added to `IdentityErrors`. Neither prints itself.
- Migration `V7__create_oauth_authorization.sql`: the table as `persistence.md` draws it, with `code_hash` unique, its checks (the document's two columns both set or both empty; `connection_id`, `code_hash` and `code_expires_at` all set or all empty; lengths) and the two indexes. The table is added to `TenancyRulesTest`'s tables with no account, and the jOOQ classes are regenerated.
- `AuthorizationRepository` port and `JooqAuthorizationRepository`: `find`, `lock`, `findByCodeHash`, `lockByCodeHash`, `insert`, and `update` (version-checked). `deleteDead` comes with LUME-318.
- Fixture: `AuthorizationRows`, which calls the repository outside any account for its own test; `testing.md` lists it.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: the code follows `domain.md`'s `CodeChallenge.verifies(verifier)`, not the task's diagram (`CodeVerifier.meets`). `start` receives the fetched document, as `domain.md` has it.
- Agreed with the user: a malformed `code_verifier` is refused with `identity.oauth_request.invalid` (`invalid_request`), as a malformed challenge is. `exchange-code.md`'s refusals have a row for it, and `domain.md` names both refusals.
- Agreed with the user: the entity mirrored all 15 columns of its row, which broke detekt's `LongParameterList` (10 for a constructor, 5 for `start`'s 6 parameters). Its fields are now grouped into `AuthorizationRequest` and `Approval`, and `start(request, now)` takes the request. `domain.md`'s diagram and text, and `start-authorization.md`'s flow, are changed to match. The table stays flat; the repository maps the two groups onto its columns.
- `update` writes only what changes after the start: the approval, `used_at` and `denied_at`.
- `Approval` is a plain class, not a data class: its `TokenHash` wraps a `ByteArray`, so a generated `equals` would compare the hash by reference.
- For LUME-318: the `least(used_at, denied_at, code_expires_at, expires_at)` index is never later than `deadSince`, so it finds every dead row and a few not yet dead. `deleteDead` must add the domain's exact condition: `expires_at` counts only while `connection_id` and `denied_at` are null.
- Reviewed by a fresh reviewer, and every point was settled.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/113
<!-- SECTION:FINAL_SUMMARY:END -->
