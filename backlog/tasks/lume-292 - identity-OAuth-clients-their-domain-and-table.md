---
id: LUME-292
title: 'identity: OAuth clients, their domain and table'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:19Z'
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
- [ ] #1 A client id is an https URL with a path and no fragment, at most 2,000 characters, or a registered client's `lume-client-` id; anything else is refused as `identity.oauth_client.unknown`
- [ ] #2 A redirect URI is `https`, or `http` on a loopback host, matched exactly, a loopback one on any port; any other is refused as `identity.oauth_client.redirect_invalid`
- [ ] #3 A client's name is 1 to 100 characters with no control characters; a client that sends none takes the host of its first redirect URI, and a document's client with none the host of its document's URL
- [ ] #4 Clients are saved and read outside any account; saving a document's client again updates it in place
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
