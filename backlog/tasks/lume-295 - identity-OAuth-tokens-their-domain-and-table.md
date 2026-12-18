---
id: LUME-295
title: 'identity: OAuth tokens, their domain and table'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:27Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-294
type: feature
project: lume-api
ordinal: 240000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `domain.md` (`OAuthToken`, `OAuthTokenKind`, `OAuthTokenValue`, `IssuedPair`),
`persistence.md` (`oauth_token` with no account, in its own migration after the connections'),
`patterns/authentication.md` (the tokens' prefixes, hashes). Of `OAuthTokenRepository` it builds
`findByHash`, `lock`, `insert`, `update` and `deleteOf`, which `ConnectionStore.end` (LUME-303) takes;
`deleteExpired` and `deleteOrphaned` come with Delete dead OAuth data (LUME-318).

The class diagram it carries:

```mermaid
classDiagram
  class OAuthToken {
    +OAuthTokenKind kind
    +TokenHash hash
    +pair(connection, now)$ IssuedPair
    +rotate(now)
  }
  class OAuthTokenKind {
    <<enum>>
    ACCESS
    REFRESH
  }
  class OAuthTokenValue {
    <<value class>>
    +OAuthTokenKind kind
    +Token token
    +generate(kind)$ OAuthTokenValue
    +parse(raw)$ OAuthTokenValue
  }
  class OAuthTokenRepository {
    <<interface>>
    +findByHash(hash, kind) OAuthToken?
    +lock(id) OAuthToken?
    +insert(token)
    +update(token) Boolean
    +deleteOf(connections) Int
  }
  Connection "1" --> "*" OAuthToken
  OAuthToken --> OAuthTokenKind
  OAuthTokenValue ..> TokenHash
  OAuthTokenRepository ..> OAuthToken
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An access token is `lume_at_` and a refresh token `lume_rt_`, each with 43 random base64url characters; only their SHA-256 is stored, and a token is looked up with its kind, so one kind's secret is never found as the other
- [ ] #2 An access token lasts an hour and a refresh token 30 days
- [ ] #3 Tokens belong to no account; deleting a connection's tokens leaves every other connection's
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
