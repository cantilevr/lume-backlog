---
id: LUME-315
title: 'identity: refresh tokens'
status: To Do
assignee: []
created_date: '2026-12-18T23:01:24Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-308
type: feature
project: lume-api
ordinal: 260000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Agents, The connection lives on, and ends cleanly.

Built from identity `use-cases/refresh-tokens.md`, `application.md` (`OAuthTokenStore.refresh`,
`OAuthTokenReader.connectionOf`, `OAuthToken.REUSE_GRACE`, `OAuthTokenReused`),
`modules/platform/limits/limits.md` (`AGENT_REFRESHES`). It ends connections with LUME-303's
`ConnectionStore.end`. Its tests follow RFC 6749 and 9700: a refresh token used twice, an access
token's secret sent as a refresh token, another known client's token.

The class diagram it carries:

```mermaid
classDiagram
  class RefreshTokens {
    <<CommandUseCase>>
    +permission OAUTH_TOKENS_ISSUE
    +execute(Command) IssuedTokens
  }
  class RefreshTokens_Command {
    +OAuthTokenValue refresh
    +String clientId
    +String? resource
  }
  class OAuthTokenStore {
    +refresh(token, clientId) IssuedTokens @OutsideAccount
  }
  class OAuthTokenReader {
    +connectionOf(value, clientId) Connection? @OutsideAccount
  }
  class LimitRule {
    <<enum>>
    AGENT_REFRESHES
  }
  RefreshTokens --> OAuthClientReader
  RefreshTokens --> OAuthTokenReader
  RefreshTokens --> PersonReader
  RefreshTokens --> OAuthTokenStore
  RefreshTokens --> ConnectionStore : end
  RefreshTokens --> RateLimits : AGENT_REFRESHES, by connection
```

The sequence is `refresh-tokens.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `grant_type=refresh_token` now works: a refresh token answers a new pair and can't be used again; the new refresh token lasts 30 days from now
- [ ] #2 A rotated token sent within 10 seconds is refused and the connection stays; after 10 seconds it ends the connection as `REFRESH_REUSED`
- [ ] #3 A person who no longer holds `identity:agents:connect` in the account has the connection ended as `MEMBERSHIP_GONE` at their next refresh
- [ ] #4 Over 60 refreshes in an hour on one connection is 429 `temporarily_unavailable`, counted in `lume.limit.refused`, while another connection's from the same address passes
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
