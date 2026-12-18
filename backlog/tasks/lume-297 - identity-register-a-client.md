---
id: LUME-297
title: 'identity: register a client'
status: To Do
assignee: []
created_date: '2026-12-18T23:00:33Z'
labels:
  - agents
milestone: m-4
dependencies:
  - LUME-292
type: feature
project: lume-api
ordinal: 242000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Agents, An agent connects and reads its account.

Built from identity `use-cases/register-client.md`, `web.md` (`OAuthController.register`,
`ClientRegistrationRequest`, `ClientRegistrationResponse`, OAuth's errors),
`modules/platform/limits/limits.md` (`CLIENT_REGISTRATIONS`, taken by the use case). Its tests follow
RFC 7591.

The class diagram it carries:

```mermaid
classDiagram
  class OAuthController {
    +POST /oauth/register
  }
  class ClientRegistrationRequest {
    +String? client_name
    +List~String~ redirect_uris
    +String? token_endpoint_auth_method
    +List~String~? grant_types
    +List~String~? response_types
  }
  class ClientRegistrationResponse {
    +String client_id
    +Long client_id_issued_at
    +String client_name
    +List~String~ redirect_uris
    +String token_endpoint_auth_method
    +List~String~ grant_types
    +List~String~ response_types
  }
  class RegisterClient {
    <<CommandUseCase>>
    +permission OAUTH_CLIENTS_REGISTER
    +execute(Command) OAuthClient
  }
  class RegisterClient_Command {
    +ClientName? name
    +List~RedirectUri~ redirectUris
    +String? caller
  }
  class OAuthClientStore {
    <<Transactional>>
    +register(name, redirectUris) OAuthClient @OutsideAccount
  }
  class LimitRule {
    <<enum>>
    CLIENT_REGISTRATIONS
  }
  OAuthController ..> ClientRegistrationRequest
  OAuthController ..> ClientRegistrationResponse
  RegisterClient ..> RegisterClient_Command
  RegisterClient --> OAuthClientStore
  RegisterClient ..> RateLimits : CLIENT_REGISTRATIONS, by the caller
```

The sequence is `register-client.md`'s.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `POST /oauth/register` with a name and 1 to 10 redirect URIs answers 201 with a new `client_id`, no secret, and the client's metadata
- [ ] #2 A bad redirect URI is `invalid_redirect_uri`; a bad name, no or too many redirect URIs, an auth method other than `none`, or a grant or response type lume doesn't offer is `invalid_client_metadata`
- [ ] #3 Over 100 registrations in an hour from one address is 429 `temporarily_unavailable` with `Retry-After`, counted in `lume.limit.refused`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
