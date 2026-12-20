---
id: LUME-297
title: 'identity: register a client'
status: Done
assignee: []
created_date: '2026-12-18T23:00:33Z'
updated_date: '2026-12-20T00:01:00Z'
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
- [x] #1 `POST /oauth/register` with a name and 1 to 10 redirect URIs answers 201 with a new `client_id`, no secret, and the client's metadata
- [x] #2 A bad redirect URI is `invalid_redirect_uri`; a bad name, no or too many redirect URIs, an auth method other than `none`, or a grant or response type lume doesn't offer is `invalid_client_metadata`
- [x] #3 Over 100 registrations in an hour from one address is 429 `temporarily_unavailable` with `Retry-After`, counted in `lume.limit.refused`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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
- Agreed with the user: an unreadable body, or a field of the wrong type, is `invalid_client_metadata` (`request.malformed`); with refusals of a redirect URI and of another field together, `invalid_client_metadata` wins, and `error_description` lists every code once, separated by spaces. `web.md` and `register-client.md` say so.
- The agents' chain arrives with LUME-304; until then `/oauth/register` runs on the everything-else chain, as the `AnonymousActor` when no credentials are sent. A browser agent from another origin is refused by that chain's CORS until then.
- `OAuthErrorHandler`, a `@RestControllerAdvice` on `OAuthController` only, ordered ahead of `ProblemHandler`, maps `Invalid`, an unreadable body and `TryLater`; anything else still falls to `ProblemHandler`. It sets the request line's refusal code itself. `Unavailable` isn't mapped yet: registration calls no outside service. `web.md` now draws `OAuthErrors` as built (`ofRegistration`, `MALFORMED_REGISTRATION`, `TOO_MANY`) and the handler.
- `ClientRegistrationRequest` ignores unknown fields (`@JsonIgnoreProperties`), since the API's mapper otherwise refuses them and RFC 7591 says to ignore them.
- A blank `client_name` counts as none, as `ClientName.orHostOf` already reads it. The answer always names `none`, lume's two grant types and `code`, whatever was sent.
- `OAuthClient.checkRedirectCount` is the domain's count rule, pulled out so the controller refuses a bad count before the limit is taken; `register` and `fromDocument` still call it.
- `LimitRule.tag` is now the name in lower kebab case, so the new rule's tag is `client-registrations`, as `patterns/metrics.md` names it; the three existing tags don't change.
- `RegisterClient` counts its own refusal in `lume.limit.refused`, as `patterns/metrics.md` says, through the `MeterRegistry`.
- `openapi.json` gains `identity:oauth-clients:register` in `Permission` and `x-held-outside-accounts` (additive); the endpoint itself is `@Hidden`.
- Testing a 429 through `RestTestClient` hangs: its Apache HttpClient retries a 429 once, sleeping for `Retry-After` (here up to an hour). The web test sends that request with the plain `Http` helper, which gained a `headers` argument on `post`, as `LimitFilterTest` does for its 429s.
- From review: Jackson's default coercion read `"client_name": 123` as the text `"123"`. `StrictText`, on each text field and list item of `ClientRegistrationRequest`, refuses a non-string as `request.malformed`, as agreed. The rest of the API still coerces scalars to text; that's outside this task.
- From review: the offered values (`none`, the grant types, `code`) live once, in `ClientRegistrationResponse`, and `AuthorizationServerMetadata` reads them; `lume.limit.refused` and its `rule` tag are `LimitRule.REFUSED` and `RULE_TAG`, shared by `LimitFilter` and `RegisterClient`.
- The limit's use case test is the only test that goes over it, so `lume.limit.refused` moves for it alone and needs no `@Isolated`.

- Agreed with the user, from review: a registration sent with another `Content-Type`, or none, answers OAuth's 400 `invalid_client_metadata`, `request.malformed`, not a 415 problem. The endpoint declares no `consumes`, and `OAuthErrorHandler` maps `HttpMediaTypeNotSupportedException` with unreadable bodies. `web.md` and `register-client.md` say so. The test helper `Http.post` takes `type = null` to send no `Content-Type`.
- Reviewed by a fresh reviewer; every point settled, fixed in later commits.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/117
<!-- SECTION:FINAL_SUMMARY:END -->
