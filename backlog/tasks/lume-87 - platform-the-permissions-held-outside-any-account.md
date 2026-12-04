---
id: LUME-87
title: 'platform: the permissions held outside any account'
status: To Do
assignee: []
created_date: '2026-12-04T11:17:18Z'
updated_date: '2026-12-04T11:17:28Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-62
type: feature
project: lume-api
ordinal: 62300
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-api docs/modules/platform/web/openapi.md

Console counts the permissions a person holds outside any account (their own and anyone's) as always held, in `useAction` and `<Can>` (lume-console patterns/access.md). Only the API's `PermissionCatalogue` knows which they are, so the spec carries them and the client exports them, rather than Console keeping a list that could fall out of step. A change to the spec alone would only be a patch, which doesn't publish the client; the change to `scripts/extras.ts` publishes it.

```mermaid
classDiagram
  class PermissionsInSpec {
    +operationPermissions(routes, catalogue) GlobalOperationCustomizer
    +securitySchemes() GlobalOpenApiCustomizer
    +heldOutsideAccounts(catalogue) GlobalOpenApiCustomizer
  }
  class PermissionCatalogue {
    +own(actor) Set~Permission~
  }
  PermissionsInSpec ..> PermissionCatalogue : own(PersonActor)
```
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The spec's Permission schema lists, under x-held-outside-accounts, every permission a person holds outside any account (their own and anyone's, from PermissionCatalogue), and a test checks it against the catalogue
- [ ] #2 The client exports them as ownPermissions, typed as Permission, and a new client version is published
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
