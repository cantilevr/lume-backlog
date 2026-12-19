---
id: LUME-292
title: 'identity: OAuth clients, their domain and table'
status: Done
assignee: []
created_date: '2026-12-18T23:00:19Z'
updated_date: '2026-12-19T01:41:00Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-291
type: feature
project: lume-api
ordinal: 237000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `domain.md` (OAuth: `OAuthClient`, `ClientIdentifier`, `OAuthClientKind`,
`ClientName`, `RedirectUri`), `persistence.md` (`oauth_client`, outside any account, in its own
migration), `testing.md` (`aClient`). Of `OAuthClientRepository` it builds `find`, `findByClientId`,
`upsertDocument`, `insert` and `update`; `deleteUnused` comes with Delete dead OAuth data (LUME-318).
identity's four OAuth migrations come one task after another, so their versions don't collide.

The class diagram it carries:

```mermaid
classDiagram
  class OAuthClient {
    +OAuthClientId id
    +ClientIdentifier clientId
    +OAuthClientKind kind
    +ClientName name
    +List~RedirectUri~ redirectUris
    +register(name, redirectUris, now)$ OAuthClient
    +fromDocument(clientId, name, redirectUris, now)$ OAuthClient
  }
  class ClientIdentifier {
    +parse(raw)$ ClientIdentifier
    +isDocument() Boolean
  }
  class OAuthClientKind {
    <<enum>>
    METADATA_DOCUMENT
    REGISTERED
  }
  class ClientName {
    +of(raw)$ ClientName
    +orHostOf(raw, uri)$ ClientName
  }
  class RedirectUri {
    +of(raw)$ RedirectUri
    +matches(sent) Boolean
    +withQuery(params) String
  }
  class OAuthClientRepository {
    <<interface>>
    +find(id) OAuthClient?
    +findByClientId(clientId) OAuthClient?
    +upsertDocument(client) OAuthClient
    +insert(client)
    +update(client) Boolean
  }
  OAuthClient --> ClientIdentifier
  OAuthClient --> OAuthClientKind
  OAuthClient --> ClientName
  OAuthClient --> RedirectUri
  OAuthClientRepository ..> OAuthClient
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A client id is an https URL with a path and no fragment, at most 2,000 characters, or a registered client's `lume-client-` id; anything else is refused as `identity.oauth_client.unknown`
- [x] #2 A redirect URI is `https`, or `http` on a loopback host, matched exactly, a loopback one on any port; any other is refused as `identity.oauth_client.redirect_invalid`
- [x] #3 A client's name is 1 to 100 characters with no control characters; a client that sends none takes the host of its first redirect URI, and a document's client with none the host of its document's URL
- [x] #4 Clients are saved and read outside any account; saving a document's client again updates it in place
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

- Domain, in `identity/internal/core/domain/`: `OAuthClient` (id, clientId, kind, name, redirectUris, fetchedAt, createdAt, lastUsedAt, version; `register`, `fromDocument`, which take 1 to 10 redirect URIs, else `redirects_too_many`), `ClientIdentifier` (`parse`, `isDocument`, `registered()`), `OAuthClientKind`, `ClientName` (`of`, `orHostOf`), `RedirectUri` (`of`, `matches`, `withQuery`). The rest of the class (`refresh`, `isStale`, `use`, `accepts`) comes with the tasks that use it.
- Error codes in `IdentityErrors`: `OAUTH_CLIENT_UNKNOWN`, `OAUTH_REDIRECT_INVALID`, `OAUTH_CLIENT_NAME_INVALID`, `OAUTH_REDIRECTS_TOO_MANY`, thrown as `InvalidValue`.
- Migration `V6__create_oauth_client.sql`: the table as `persistence.md` draws it, with checks on its lengths, kind, redirect count and `fetched_at` set only for a metadata document, and the `last_used_at` index; added to `TenancyRulesTest`'s tables that belong to no account. jOOQ classes regenerated.
- `OAuthClientRepository` port and `JooqOAuthClientRepository`: `find`, `findByClientId`, `upsertDocument` (`insert ... on conflict (client_id) do update` the name, redirect URIs and `fetched_at`, raising the version, returning the row), `insert`, `update` (version-checked).
- Fixtures: `AgentBuilder.aClient(kind, redirectUris, name)`, imported by `IdentityFixtures`.
- Tests: domain tests for each value type and `OAuthClient`; a repository test for saving and reading outside any account and upserting a document's client in place.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `OAuthClient` carries every column of `oauth_client` (`fetchedAt`, `createdAt`, `lastUsedAt`, `version`) so the row round-trips, but only `register` and `fromDocument`; `refresh`, `isStale`, `use` and `accepts` come with the tasks that use them.
- `RedirectUri` has `host` and `isLoopback`, as `domain.md`'s diagram does; `matches` uses `isLoopback`.
- `upsertDocument` raises the row's version, as every update does; `persistence.md` says so now.
- `ClientRows` is a new fixture calling `OAuthClientRepository` outside any account, for its own test; `testing.md` lists it.
- Agreed with the user, and written into `domain.md`:
  - `ClientIdentifier.registered(now)`, not `registered()`: the UUIDv7 is made at the client's creation moment, as identity's other ids are.
  - A `client_name` of only spaces counts as none, and takes the host.
  - A host over 100 characters is cut to 100 for the name, so a client is never refused for a name it didn't send.
- A scheme is taken only in lowercase (`https`, `http`); `HTTPS://` is refused as unknown or redirect_invalid.
- Reviewed by a fresh reviewer; every point settled.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/112
<!-- SECTION:FINAL_SUMMARY:END -->
