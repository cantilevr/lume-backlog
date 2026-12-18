---
id: LUME-299
title: 'identity: resolve a client from its metadata document'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:39Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-298
type: feature
project: lume-api
ordinal: 244000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `application.md` (`ClientResolver`, `ResolvedClient`, `OAuthClientReader`),
`testing.md` (`FakeClientMetadataFetcher`). Its tests use the fake fetcher.

The class diagram it carries:

```mermaid
classDiagram
  class ClientResolver {
    <<service>>
    +resolve(clientId) ResolvedClient
  }
  class OAuthClientReader {
    <<ReadOnly>>
    +byClientId(clientId) OAuthClient? @OutsideAccount
  }
  class ResolvedClient {
    +OAuthClient client
    +Boolean fetched
  }
  ClientResolver --> OAuthClientReader : registered, or a document under a day old
  ClientResolver --> ClientMetadataFetcher
```

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A registered client is read as saved; a client named by a document URL is fetched at most once a day, its name and redirect URIs taken from the document
- [ ] #2 A document whose `client_id` isn't its own URL, that has no `redirect_uris`, or that names an auth method other than `none`, is refused as `identity.oauth_client.unreadable`
- [ ] #3 When a fetch fails, a copy under 30 days old serves; with none, the client is `identity.oauth_client.unreadable`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
