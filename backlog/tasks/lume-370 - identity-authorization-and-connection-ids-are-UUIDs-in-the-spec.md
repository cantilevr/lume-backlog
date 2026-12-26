---
id: LUME-370
title: 'identity: authorization and connection ids are UUIDs in the spec'
status: Done
assignee: []
created_date: '2026-12-21T01:43:47Z'
updated_date: '2026-12-26T01:16:00Z'
labels:
  - agents
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Every id in a path in `openapi.json` is `format: uuid` (`accountId`, `wineId`), and one that isn't a UUID answers 400 `request.malformed`, naming the parameter as `request.field.malformed` (platform `errors.md`). Three paths are the exception. The two authorization ones, `GET /identity/authorizations/{id}` and `POST /identity/authorizations/{id}/denial`, are the first two: `AgentController` takes `id` as a `String` and answers one that isn't a UUID as 404 `identity.authorization.not_found`, so the spec types it as any string and the clients can't check it from `schemas`. Allow's body, `AllowAuthorizationRequest.authorization`, is the same, though Request a sign-in link already answers an `authorization` that isn't a UUID with 400 `request.field.malformed`. Console checks it with its own `z.uuid()` instead (LUME-311). Found while building LUME-311.

Type it as `UUID`, as every other path id is, so a malformed id answers 400 like every other one.

Disconnect an agent (LUME-321) was built the same way: `DELETE /accounts/{accountId}/identity/agents/{connectionId}` takes `connectionId` as a `String` and answers one that isn't a UUID as 404 `identity.agent.not_found`. It changes with them.

Integration branch: chore/uuid-path-ids

Built from lume-api `docs/modules/platform/error/errors.md` (a path value of the wrong type) and identity's `get-authorization.md`, `deny-authorization.md`, `allow-authorization.md`, `disconnect-agent.md`.

Docs to update: identity's `get-authorization.md`, `deny-authorization.md`, `allow-authorization.md` and `disconnect-agent.md`, their "isn't a UUID" rows; lume-console `pages/connect.md`, Calls, once Console takes the client (`isAuthorizationId` then uses the client's `schemas.GetAuthorizationParams`, as `accountId` does).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `openapi.json` types the `id` of `/identity/authorizations/{id}` and `/identity/authorizations/{id}/denial` as `format: uuid`
- [x] #2 An id there that isn't a UUID answers 400 `request.malformed`, with `id` as `request.field.malformed`, as every other path id does
- [x] #3 Allowing with an `authorization` that isn't a UUID answers 400 `request.malformed`, with `authorization` as `request.field.malformed`, and the spec types it as `format: uuid`
- [x] #4 Disconnecting an agent with a `connectionId` that isn't a UUID answers 400 `request.malformed`, with `connectionId` as `request.field.malformed`, and the spec types it as `format: uuid`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `AgentController` takes the authorizations' `id` and `connectionId` as `UUID`, as `accountId` is, and `AllowAuthorizationRequest.authorization` becomes a `UUID`, as `RequestSignInLinkRequest`'s is. Its own parsing (`uuidOf`, `authorizationOf`) goes, so the machinery answers a malformed one with 400.
- `ProblemHandler` answers a blank path value as malformed too.
- `openapi.json` is regenerated.
- The web tests' "isn't a UUID" cases expect the 400 and the field at fault; the 404 stays for an unknown id.
- identity's four use case docs drop "or an id that isn't a UUID" from their 404 rows and gain a 400 row, as `request-sign-in-link.md` has; `web.md`'s `AllowAuthorizationRequest` and `errors.md`'s path value row follow.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- A blank path value (`/identity/authorizations/%20`) answered 500 `server.error`: Spring converts it to no value and raises `MissingPathVariableException`, which `ProblemHandler` didn't handle. Every `UUID` path id had this, `accountId` included; fixed once, in `ProblemHandler`.
- Path ids are parsed as every other one is, by `UUID.fromString`, which also takes short forms such as `1-1-1-1-1`. The controller's stricter check is gone, so those answer 404 as unknown.
- oasdiff counts each added `format: uuid` as a breaking change, so the `version` check needs the `breaking-change` label, and merging releases a major version.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/155
<!-- SECTION:FINAL_SUMMARY:END -->
