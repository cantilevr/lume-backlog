---
id: LUME-304
title: 'identity: the agents'' chain on /mcp'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:53Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-303
  - LUME-296
type: feature
project: lume-api
ordinal: 249000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `security.md` (`OAuthTokenFilter`, `BearerChallenge`, the agents' chain, its CORS,
`SessionFilter` on the everything-else chain, the sequence), `application.md` (`OAuthTokenReader.active`,
`OAuthTokenStore.touch`), `modules/platform/web/openapi.md` (`AgentCalls`). `/mcp` itself comes in LUME-306,
and a token's way through to a tool is checked with the first tool (LUME-308).

The class diagram it carries:

```mermaid
classDiagram
  class AgentCalls {
    <<object>>
    +paths /mcp, /oauth/**, /.well-known/**
  }
  class SecurityConfig {
    +agentChain(http, tokenReader, tokenStore, challenge, clock) SecurityFilterChain
  }
  class OAuthTokenFilter {
    +doFilter(request, response, chain)
  }
  class BearerChallenge {
    <<configuration>>
    +header() String
  }
  class SessionFilter {
    +doFilter(request, response, chain)
  }
  class OAuthTokenReader {
    <<ReadOnly>>
    +active(value) ActiveOAuthToken? @OutsideAccount
  }
  class OAuthTokenStore {
    <<Transactional>>
    +touch(token) Boolean @OutsideAccount
  }
  SecurityConfig ..> AgentCalls : the chain's paths, its CORS
  SecurityConfig ..> OAuthTokenFilter
  OAuthTokenFilter ..> OAuthTokenReader : the live access token
  OAuthTokenFilter ..> OAuthTokenStore : touch, at most hourly
  OAuthTokenFilter ..> BearerChallenge : when refused
  OAuthTokenFilter ..> AgentActor : the actor
  SessionFilter ..> OAuthTokenValue : refuses an agent's token
```

The sequence is `security.md`'s, The agents' chain.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A request to `/mcp` with no token, a session's token or a refresh token answers 401 `auth.required` with `WWW-Authenticate: Bearer` naming the protected resource's metadata; an access token that doesn't work adds `error="invalid_token"`
- [ ] #2 A session cookie never reaches `/mcp`; an agent's access token on any path outside the agents' chain is refused 401 `auth.required`, and `/oauth/...` and `/.well-known/...` let any request through as the `AnonymousActor`
- [ ] #3 Any origin may call `/mcp`, `/oauth/token`, `/oauth/register`, `/oauth/revoke` and `/.well-known/...` without credentials, with the design's methods and headers; no origin may call them with credentials
- [ ] #4 A live access token lets the request through as its `AgentActor`, and its last use is recorded at most once an hour
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
