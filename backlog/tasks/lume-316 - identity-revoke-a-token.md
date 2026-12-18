---
id: LUME-316
title: 'identity: revoke a token'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:27Z'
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
