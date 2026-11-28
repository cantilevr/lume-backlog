---
id: LUME-25
title: 'platform: actors and the dispatcher'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-11-28T23:53:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-24
type: feature
project: lume-api
ordinal: 25000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-api docs/modules/platform/security/actors.md, command/dispatcher.md, web/openapi.md, patterns/permissions.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A use case runs only when the actor holds its permission; otherwise 403 with the code in errors.md; until identity exists, DenyingPermissionGate refuses everything
- [x] #2 A use case of a product the account has off is refused; until account exists, NoProductGate says no account has any product
- [x] #3 Anonymous, Person, Admin and System actors, and the moment, reach CurrentCall as platform/security/actors.md says; every use case declares its permission, checked by the compiler
- [x] #4 Each operation's permission is written into the spec as its security scope, and every permission into the `Permission` enum schema
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `modules/platform/security/actors.md`, `modules/platform/command/dispatcher.md`, `modules/platform/web/openapi.md`, `patterns/permissions.md`, `patterns/commands.md`, `patterns/authentication.md`, `patterns/tenancy.md` ("Products"), `patterns/offline.md`, `modules/identity/security.md` and `modules/platform/testing/testing.md`.

**Actors and the current call, in `platform.security`.**
- `Actor`, a sealed interface with `own: Set<Permission>`: `AnonymousActor`, `PersonActor(person, session)`, `AdminActor`, `SystemActor`. Each `own` starts empty. The open, admin, system and person permissions are added by the modules that bring the use cases.
- `SessionId`, a value class beside the actors (agreed: in `platform.security`, not `shared`).
- `CurrentCall(actor, commandId, occurredAt, causedBy)`, held in a `ScopedValue`. `CommandId` goes in `platform.command`.
- **Spring Security comes in now (agreed).** `spring-boot-starter-security` is added. `platform` declares a fallback `SecurityFilterChain` that lets every request through with no actor: no CSRF, no sessions, no login and no default headers. It's an auto-configured bean only while no module declares a chain, so identity's `SecurityConfig` replaces it. An actor reaches Spring Security's context as `ActorAuthentication(actor)`, which identity's filters will set.
- `CallFilter` runs right after Spring Security's chain. It binds `CurrentCall` around the rest of the request:
  - the actor from `ActorAuthentication`, or `AnonymousActor` when there's none;
  - the command id from `Idempotency-Key`; a key that isn't a UUID answers 400 `request.idempotency_key.invalid`;
  - `occurredAt` from `Lume-Occurred-At` (ISO-8601), or the clock's now. A value that can't be read, is in the future, or is more than 7 days old answers 400 `command.occurred_at.invalid` (agreed). That code joins `PlatformErrors` and errors.md's table.
  - The filter writes the problem itself, through `Problems`, since `ProblemHandler` doesn't see filters.

**Permissions and the gates.**
- `Permission(module, resource, verb)` with `key` `<module>:<resource>:<verb>`. Its `init` refuses anything that isn't lowercase, with hyphens allowed in the verb.
- `PermissionGate.allows(actor, account, permission)` and `granted(actor, account)`, and `ProductGate.hasProduct(account, product)`.
- `DenyingPermissionGate` and `NoProductGate` are auto-configured with `@ConditionalOnMissingBean`, so a module's own gate replaces them. Registered in `AutoConfiguration.imports`, where `@ConditionalOnMissingBean` is reliable.

**Use cases and the dispatcher, in `platform.command`.**
- `Command<R>`, `Query<R>`, `ForAccount(account)`, and `UseCase<I, R>` with an abstract `val permission: Permission`, so the compiler refuses a use case without one. `CommandUseCase<C, R>` and `QueryUseCase<Q, R>`.
- At startup, `Dispatcher` maps each command and query type to its use case, from the type argument read with `ResolvableType`. It refuses to start when a type has two use cases, or when a use case's type can't be resolved. A command type with no use case is refused when sent.
- `send(command)` and `ask(query)` read `CurrentCall`, then check, in order:
  1. the permission, through `PermissionGate`, for the command's account when it's `ForAccount`, or none; refused with 403 `access.denied`;
  2. the product, when the permission's module is a product, through `ProductGate` for that account; refused with 403 `product.off`. A product use case without an account is refused the same way.
  
  Then it runs the use case.
- Left to later tasks: the hash, claims, the result's storage and the missing-key refusal (LUME-27); the check that the account is open (retention); `undo`; and skipping a listener's command quietly when its product is off (events, LUME-39).

**The spec.**
- `@Sends(Command::class)` on a controller method names what it sends (agreed). A springdoc `OperationCustomizer` looks the type up in the dispatcher's map and writes `security: [{session: [<permission key>]}]`. A `session` security scheme (the `lume_session` cookie) goes into `components`.
- An `OpenApiCustomizer` writes `Permission`, a string enum of every use case's permission key, sorted.
- A test fails on a controller method that has no `@Sends`. Today the only controllers are test fixtures, so the committed `openapi.json` gains only the `session` scheme and an empty `Permission`.

**Tests**, against `TestModule`:
- `UseCaseTest`, in `platform.testing.fixtures`: `send(command, as)` and `ask(query, as)` bind `CurrentCall` as `CallFilter` would, and go through the real dispatcher. There's an `attempt` and `refusalCode` helper.
- `TestModule` gains `TestCommand`, `TestQuery`, `TestUseCase`, `TestQueryUseCase`, and a product use case (under `Module.CELLAR`), with a `@TestComponent` permission gate and product gate that the tests set.
- Dispatcher: a use case runs when allowed, and is refused with `access.denied` otherwise. With the defaults, everything is refused. A product use case is refused with `product.off` for an account without it, and runs with it. A query can't be sent, and a command type with two use cases stops startup.
- The actor and moment: a use case sees each of the four actors and the moment in `CurrentCall`. Over HTTP, through a fixture controller:
  - Anonymous with no credentials;
  - the idempotency key and `Lume-Occurred-At` read, with each refusal tested.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before starting: Spring Security comes in now, with a permissive fallback chain; `SessionId` lives in `platform.security`; `Lume-Occurred-At` is refused with 400 `command.occurred_at.invalid`, both when it can't be read and when it's out of range; a controller method names its command with `@Sends`.
- `SecurityDefaults` is one auto-configuration (in `AutoConfiguration.imports`). It holds the two default gates and the fallback chain, each `@ConditionalOnMissingBean`, and it's ordered before Spring Boot's own web and management security, so Boot's default chain never appears. Spring Boot's `UserDetailsServiceAutoConfiguration` is excluded in `application.yaml`, so no generated password is made or logged. `/health` on both ports is unchanged; `HealthTest` passes as before.
- `PermissionGate` decides alone, `own` included; the dispatcher never reads `actor.own`. That's how "until identity exists, `DenyingPermissionGate` refuses everything" holds, `SystemActor` included. Every actor's `own` is empty for now: the open, admin, person and system permissions belong to the modules that bring those use cases. Platform can't name them (it depends only on `shared`), so when the first one comes, how `own` is filled will need a decision. I haven't decided it here.
- `CallFilter` writes its problems itself, through `Problems` and the app's `JsonMapper`, with the request's path as `instance`, as Spring MVC sets it on `ProblemHandler`'s. Spring Boot registers `ProblemDetail`'s Jackson mixin on that mapper, so the body is the one `ProblemHandler` would send. No new `Refusal` kind was needed.
- A key is accepted only in the canonical 8-4-4-4-12 form, because `UUID.fromString` alone accepts `1-1-1-1-1`. A `Lume-Occurred-At` exactly 7 days old, or exactly now, is accepted.
- Spring Security's `AnonymousAuthenticationToken` counts as no credentials, so identity's chains don't have to turn anonymous off. Any other non-`ActorAuthentication` is a bug: it's logged and answered with our 500 `server.error` problem, never read as anonymous. (Before a fresh review, it was thrown out of the filter, where it got Spring Boot's own error body instead.)
- The dispatcher checks the permission before the product, so someone without the permission learns nothing about the account's products.
- The test use cases are in `TestUseCases`, not `TestModule`: `TestModule` is imported by `TestDatabase`, so its use cases would enter every context, `OpenApiTest`'s too, and the committed spec's `Permission` enum.
- `UseCaseTest`'s actor parameter is `by`, not `as`, since `as` is a Kotlin keyword. `UseCaseTest`, like `WebTest`, is a concrete class: detekt refuses an abstract class with no abstract member.
- The committed `openapi.json` gains the `session` scheme (the `lume_session` cookie) and `Permission` with `"enum": []`, empty until the first real use case (LUME-40 on). JSON Schema says an enum SHOULD have a value, and Orval may type an empty one as `never`; this will matter only once the clients are generated (LUME-47), and by then there are permissions.
- Removed in review, judged not worth keeping: the tests of the spec's scopes and enum, and of Person and Admin reaching `CurrentCall` over HTTP, with their `TestCredentials` chain. `OpenApiTest` still catches any change to the committed spec, and identity's sign-in tests will reach `CallFilter` through real chains.
- For later tasks, from a fresh review:
  - identity's CORS table (`modules/identity/security.md`) allows only `Content-Type` and `Idempotency-Key`. Browsers couldn't send `Lume-Occurred-At` once CORS is on (LUME-53).
  - springdoc applies plain `OperationCustomizer`/`OpenApiCustomizer` beans only to the default spec, not to a `GroupedOpenApi`. When the admin group arrives, the permission scopes and the existing `refusals` customiser need to be `Global...Customizer`s, or the admin operations get neither.
  - `Permission` has no JSON form yet. A response carrying permissions (identity's "me", LUME-54) would write `{module, resource, verb, key}` instead of the key string the `Permission` schema promises. It needs a serializer in `JsonConfig`, like `Module`'s.
- Left out, as planned: the hash, claims and the missing-key refusal (LUME-27); the account-open check; `undo`; and skipping a listener's command quietly when its product is off (LUME-39).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/9
<!-- SECTION:FINAL_SUMMARY:END -->
