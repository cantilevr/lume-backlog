---
id: LUME-316
title: 'identity: revoke a token'
status: In Progress
assignee: []
created_date: '2026-12-18T23:01:27Z'
updated_date: '2026-12-21T10:53:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-315
type: feature
project: lume-api
ordinal: 261000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Agents, The connection lives on, and ends cleanly.

Built from identity `use-cases/revoke-token.md`, `web.md` (revocation, RFC 7009).

The class diagram it carries:

```mermaid
classDiagram
  class OAuthController {
    +POST /oauth/revoke
  }
  class RevokeToken {
    <<CommandUseCase>>
    +permission OAUTH_TOKENS_REVOKE
    +execute(Command)
  }
  class RevokeToken_Command {
    +OAuthTokenValue? token
    +String clientId
  }
  RevokeToken --> OAuthTokenReader : liveConnectionOf
  RevokeToken --> ConnectionStore : end, REVOKED
```

The sequence is `revoke-token.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Revoking a live access or refresh token ends its connection as `REVOKED`, so neither of its tokens works
- [ ] #2 An expired, rotated, unknown or another client's token answers 200 too, and changes nothing
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity's `use-cases/revoke-token.md`, `application.md`, `web.md` and `testing.md`, which already describe it:

- **Permission**: `IdentityPermissions.OAUTH_TOKENS_REVOKE` (`identity:oauth-tokens:revoke`), among `anonymous`.
- **Application**:
  - `OAuthTokenReader.liveConnectionOf(value, client)`: `findByHash` with the value's own kind, live (`isLive`: not expired, not rotated), its connection read across accounts, the client's and not ended; none otherwise. Outside any account, read-only.
  - `RevokeToken` (`OAUTH_TOKENS_REVOKE`, not claimed): `Command(token: OAuthTokenValue?, clientId: String)`; no token, or no live connection, does nothing; otherwise `ConnectionStore.end(account, connection, REVOKED)`, which deletes both tokens and is logged under the account. `client_id` that isn't a `ClientIdentifier` is just another client: nothing to do.
- **Web**: `OAuthController.revoke`, `POST /oauth/revoke`, form-encoded: `token` and `client_id` required and each sent once (`identity.oauth_request.invalid`, mapped to `invalid_request` naming it); `token_type_hint` and anything else ignored; `OAuthTokenValue.parse(token)` gives none for a value not of a token's form; answers 200 with no body.
- **Tests**:
  - `RevokeTokenTest`: a live access token and a live refresh token each end the connection as `REVOKED`, deleting both tokens, logged under the account; an expired, rotated, unknown, malformed or another client's token, and one whose connection ended, change nothing.
  - `RevokeTokenWebTest`: 200 with no body for a live token, after which the refresh is `invalid_grant` and the access token no longer reaches `/mcp`; 200 for the expired, rotated, unknown and another client's, leaving the connection; a missing or duplicated `token` or `client_id` is `invalid_request`.
  - `IdentityPermissionsTest` gains the permission.
<!-- SECTION:PLAN:END -->
