---
id: LUME-298
title: 'identity: fetch a client''s metadata document safely'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:36Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-292
type: feature
project: lume-api
ordinal: 243000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `application.md` (`ClientMetadataFetcher`, `ClientMetadata`, the refused
addresses), `testing.md` (`HttpClientMetadataFetcherTest`, `FakeClientMetadataFetcher`),
`patterns/authentication.md`. The adapter's own tests run against WireMock over https; the fake is
built here for every other test.

The class diagram it carries:

```mermaid
classDiagram
  class ClientMetadataFetcher {
    <<interface>>
    +fetch(url) ClientMetadata
  }
  class HttpClientMetadataFetcher
  class FakeClientMetadataFetcher
  class ClientMetadata {
    +String clientId
    +String? clientName
    +List~String~ redirectUris
    +String? tokenEndpointAuthMethod
  }
  HttpClientMetadataFetcher ..|> ClientMetadataFetcher
  FakeClientMetadataFetcher ..|> ClientMetadataFetcher
  ClientMetadataFetcher ..> ClientMetadata
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A document is fetched over https only, and read as JSON into its client id, name, redirect URIs and auth method
- [ ] #2 A host resolving to a private, loopback, link-local or other refused range, in IPv4, IPv6 or IPv4-mapped form, or to one good and one refused address, isn't fetched; the address checked is the one connected to
- [ ] #3 An answer slower than 5 seconds, over 5 KB or redirecting is refused
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
