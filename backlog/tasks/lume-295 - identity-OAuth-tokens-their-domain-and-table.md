---
id: LUME-295
title: 'identity: OAuth tokens, their domain and table'
status: Done
assignee: []
created_date: '2026-12-18T23:00:27Z'
updated_date: '2026-12-19T02:56:00Z'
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
- [x] #1 An access token is `lume_at_` and a refresh token `lume_rt_`, each with 43 random base64url characters; only their SHA-256 is stored, and a token is looked up with its kind, so one kind's secret is never found as the other
- [x] #2 An access token lasts an hour and a refresh token 30 days
- [x] #3 Tokens belong to no account; deleting a connection's tokens leaves every other connection's
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `domain.md` (OAuth), `persistence.md` (OAuth's tables, the repositories), `patterns/authentication.md` (agents' tokens) and `testing.md` (OAuth and agents):

- Domain, in `identity/internal/core/domain/`: `OAuthTokenKind` (`ACCESS`, an hour, `lume_at_`; `REFRESH`, 30 days, `lume_rt_`), each with its `lifetime` and `prefix`. `OAuthTokenValue`, the token the agent holds: its kind's prefix then a `Token`; `generate(kind)`, `parse(raw)` (none for any other form), `hash()` (the `Token`'s), printing `OAuthTokenValue(***)`. `OAuthToken` (id, connection, kind, tokenHash, createdAt, expiresAt, lastUsedAt, rotatedAt, version) with `pair(connection, now)`, answering an `IssuedPair` (both tokens and their values), `rotate(now)` and `isLive(now)`, which `rotate` takes as its rule: `rotate` takes a live refresh token only and fails loudly otherwise. `OAuthTokenId` is the domain's own, a UUIDv7 made at its creation. `touch`, `isTouchDue`, `isInReuseGrace`, `lastUse` and `KEPT_EXPIRED` come with the tasks that use them.
- Migration `V9__create_oauth_token.sql`: `identity.oauth_token` as `persistence.md` draws it, with no account and no policy, `connection_id` with no foreign key, `kind` in `access` or `refresh`, `token_hash` unique, `last_used_at` only on access and `rotated_at` only on refresh, and the indexes on `(connection_id)` and `(kind, expires_at)`. The jOOQ classes are regenerated; `TenancyRulesTest` lists it among the tables without `account_id`.
- `OAuthTokenRepository` port and `JooqOAuthTokenRepository`: `findByHash(hash, kind)`, `lock(id)`, `insert`, `update` (version-checked, answering whether a row matched) and `deleteOf(connections)`, answering how many went. `deleteExpired` and `deleteOrphaned` come with LUME-318.
- Fixture: `OAuthTokenRows`, calling the repository outside any account, as `AuthorizationRows`; `testing.md` lists it.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Scope follows LUME-293's precedent: only what the task's diagram lists. `OAuthToken` has `pair`, `rotate`, and `isLive`, which `rotate` takes as its rule (`rotate` fails loudly on an access token, a rotated one or an expired one). `lastUsedAt` is a stored field only; `touch` comes with the task that uses it.
- `OAuthTokenValue` is a value class over the text the agent holds; `kind` and `token` are read from it, and its constructor is private, so a value exists only through `generate` or `parse`. The diagram's `tokenHash` and nullable `parse` are `domain.md`'s, where the task's diagram abbreviates them (`hash`, `parse` without `?`).
- `OAuthTokenId` lives in `OAuthToken.kt`, as `AuthorizationId` lives in `Authorization.kt`.
- The migration includes both of `persistence.md`'s indexes, the sweep's `(kind, expires_at)` too, as V7 included `oauth_authorization`'s sweep index before its sweep.
- `deleteOf` takes a collection, as `ConnectionStore` will pass `deleteInactive`'s ids; an empty one deletes nothing.
- Lifetimes sit in a private `TokenLifetimes` object, following `LinkPurpose`'s `Lifetimes`; the name differs because two private top-level objects of one name in a package compile to the same JVM class.
- Reviewed by a fresh reviewer, and every point was settled: the cross-column checks moved to the end of the table, and the lifetimes written as `LinkPurpose` writes them.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/115
<!-- SECTION:FINAL_SUMMARY:END -->
