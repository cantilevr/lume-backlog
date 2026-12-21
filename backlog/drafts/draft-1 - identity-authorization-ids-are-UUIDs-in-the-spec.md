---
id: DRAFT-1
title: 'identity: authorization ids are UUIDs in the spec'
status: Draft
assignee: []
created_date: '2026-12-21T01:43:47Z'
labels:
  - agents
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Every id in a path in `openapi.json` is `format: uuid` (`accountId`, `wineId`), and one that isn't a UUID answers 400 `request.malformed`, naming the parameter as `request.field.malformed` (platform `errors.md`). The two authorization paths, `GET /identity/authorizations/{id}` and `POST /identity/authorizations/{id}/denial`, are the exception: `AgentController` takes `id` as a `String` and answers one that isn't a UUID as 404 `identity.authorization.not_found`, so the spec types it as any string and the clients can't check it from `schemas`. Allow's body, `AllowAuthorizationRequest.authorization`, is the same, though Request a sign-in link already answers an `authorization` that isn't a UUID with 400 `request.field.malformed`. Console checks it with its own `z.uuid()` instead (LUME-311). Found while building LUME-311.

Type it as `UUID`, as every other path id is, so a malformed id answers 400 like every other one.

LUME-321 (disconnect an agent), not built yet, is designed the same way: `disconnect-agent.md` answers a connection id that isn't a UUID as 404 `identity.agent.not_found`. The same rule applies to it, so this is best planned before it, or into it.

Not part of Cellar: Agents unless planned into it: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Built from lume-api `docs/modules/platform/error/errors.md` (a path value of the wrong type) and identity's `get-authorization.md`, `deny-authorization.md`, `allow-authorization.md`.

Docs to update: identity's `get-authorization.md`, `deny-authorization.md` and `allow-authorization.md`, their "isn't a UUID" rows; lume-console `pages/connect.md`, Calls, once Console takes the client (`isAuthorizationId` then uses the client's `schemas.GetAuthorizationParams`, as `accountId` does).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `openapi.json` types the `id` of `/identity/authorizations/{id}` and `/identity/authorizations/{id}/denial` as `format: uuid`
- [ ] #2 An id there that isn't a UUID answers 400 `request.malformed`, with `id` as `request.field.malformed`, as every other path id does
- [ ] #3 Allowing with an `authorization` that isn't a UUID answers 400 `request.malformed`, with `authorization` as `request.field.malformed`, and the spec types it as `format: uuid`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
