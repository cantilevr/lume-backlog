---
id: LUME-297
title: 'identity: register a client'
status: In Progress
assignee: []
created_date: '2026-12-18T23:00:33Z'
updated_date: '2026-12-19T03:32:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From identity `use-cases/register-client.md`, `web.md` (`OAuthController.register`, `ClientRegistrationRequest`, `ClientRegistrationResponse`, OAuth's errors), `application.md` (`OAuthClientStore`, error codes), `platform/limits/limits.md` (`CLIENT_REGISTRATIONS`) and `patterns/metrics.md` (`lume.limit.refused`):

- `platform/limits`: `LimitRule.CLIENT_REGISTRATIONS`, a one-hour window; `LimitSettings.clientRegistrationsPerHour`, 100 by default, at least 1. Each rule's `tag` is its name in kebab case, so the new rule is `client-registrations`, as `patterns/metrics.md` names it.
- Domain: `IdentityErrors.OAUTH_AUTH_METHOD_UNSUPPORTED`; the redirect URIs' count check pulled out of `OAuthClient` so the controller's `Fields` refuses it before anything is counted, and the domain still enforces it.
- Application: `IdentityPermissions.OAUTH_CLIENTS_REGISTER`, among `anonymous`. `OAuthClientStore.register(name, redirectUris)`, `@OutsideAccount`: `OAuthClient.register` with the name, or the first redirect URI's host (`ClientName.orHostOf`), and `insert`. `RegisterClient`, a `CommandUseCase`: with a `caller`, it takes `RateLimits.take(CLIENT_REGISTRATIONS, caller)`; over it, it counts `lume.limit.refused` with `rule=client-registrations` and throws `TryLater(request.too_many)`. With no caller (from inside the cluster), nothing is taken, as `ANONYMOUS` does.
- Web: `OAuthController`, `@Hidden`, `POST /oauth/register` taking JSON `ClientRegistrationRequest` (unknown fields ignored). `Fields` collects each redirect URI (`RedirectUri.of`), their count, the name (blank is absent), and the method and types (`none`; within `authorization_code`, `refresh_token`; within `code`). The caller is `ClientAddress.of(request)`. It answers 201 `ClientRegistrationResponse`: `client_id`, `client_id_issued_at` (epoch seconds), `client_name`, `redirect_uris`, `none`, lume's two grant types and `code`. No secret.
- `OAuthErrors` and an advice scoped to `OAuthController`, mapping refusals to `{"error", "error_description"}`: `invalid_redirect_uri` when every refused field is a redirect URI, else `invalid_client_metadata`, the codes in `error_description`; an unreadable body is `invalid_client_metadata` (`request.malformed`); `TryLater` is 429 `temporarily_unavailable` with `Retry-After`; `Unavailable` 503 `temporarily_unavailable`. Each sets the request line's refusal code. Only what registration needs; the token endpoint's mappings come with its task.
- Docs: `register-client.md`, `web.md` (the two agreed answers below), `application.md`, `limits.md`, `observability/metrics.md`.
- Tests: `RegisterClientTest` (registers with a name, and with none takes the first redirect's host; over 100 in the hour from one address is `TryLater` and counted; another address passes; no caller isn't limited), `RegisterClientWebTest` (201 body per RFC 7591; each refusal's error; unknown fields ignored; 429 with `Retry-After`), `RateLimitsTest` for the new rule's window, `LimitSettingsTest`, domain tests for the count check.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: an unreadable body, or a field of the wrong type, is `invalid_client_metadata`; with refusals of a redirect URI and of another field together, `invalid_client_metadata` wins, and `error_description` lists every code.
- The agents' chain arrives with LUME-304; until then `/oauth/register` runs on the everything-else chain, as the `AnonymousActor` when no credentials are sent.
<!-- SECTION:NOTES:END -->
