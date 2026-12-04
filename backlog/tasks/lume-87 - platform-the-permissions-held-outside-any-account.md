---
id: LUME-87
title: 'platform: the permissions held outside any account'
status: Done
assignee: []
created_date: '2026-12-04T11:17:18Z'
updated_date: '2026-12-04T13:15:00Z'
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
- [x] #1 The spec's Permission schema lists, under x-held-outside-accounts, every permission a person holds outside any account (their own and anyone's, from PermissionCatalogue), and a test checks it against the catalogue
- [x] #2 The client exports them as ownPermissions, typed as Permission, and a new client version is published
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/modules/platform/web/openapi.md`.

- `PermissionCatalogue` gains `heldOutsideAccounts`: a person's own permissions and anyone's, which `own(PersonActor)` now answers (agreed, so the spec doesn't need a made-up `PersonActor` to ask `own`).
- `SpecGroups.permissions(...)` builds the `Permission` enum schema; the public spec's also gets `x-held-outside-accounts`: `catalogue.heldOutsideAccounts`, sorted (agreed, in place of a customiser in `PermissionsInSpec`). The admin spec carries none (agreed).
- `clients/scripts/extras.ts` reads it and writes `export const ownPermissions: readonly Permission[]` for a spec that has it (agreed: typed as `Permission[]`, not `as const`, so `includes(permission)` type-checks).
- `openapi.json` regenerated (`./gradlew test -PwriteOpenApi`).
- Tests: `SpecGroupsTest` (the public spec's list is the person's own, sorted; the admin spec has none); `PermissionCatalogueTest` (`heldOutsideAccounts`); `clients.test.ts` (`ownPermissions` is the spec's list; the admin client has none).
- `scripts/clients.sh` also publishes a client when its spec's `x-held-outside-accounts` changed since its latest release, since oasdiff doesn't read it (agreed, after review); `openapi.md`'s Publishing table gains that row.
- Docs: `platform/web/openapi.md` (the `Permission` paragraph, the extras list, the read-back test, Publishing) and `platform/security/actors.md` (`heldOutsideAccounts` in the diagram and the text).

```mermaid
classDiagram
  class SpecGroups {
    +publicSpec(catalogue) GroupedOpenApi
    +adminSpec(catalogue) GroupedOpenApi
    -permissions(permissions, heldOutsideAccounts) OpenApiCustomizer
  }
  class PermissionCatalogue {
    +Set~Permission~ declared
    +Set~Permission~ heldOutsideAccounts
    +own(actor) Set~Permission~
  }
  SpecGroups ..> PermissionCatalogue : declared, heldOutsideAccounts, own(AdminActor)
```
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: the list is written in `SpecGroups`, beside the enum it belongs to, not by a new customiser in `PermissionsInSpec` as the task's diagram drew.
- Agreed: `PermissionCatalogue.heldOutsideAccounts` rather than calling `own` with a placeholder `PersonActor`, since `own` takes an actor instance and `PersonActor` needs a person and a session.
- The public spec now lists six: `account:accounts:list-mine`, `identity:me:change-language`, `identity:me:view`, `identity:sessions:end`, `identity:sessions:open`, `identity:sign-in-links:request`.
- After a fresh-context review: the client test now checks the api client's list is non-empty and the admin client has none (it compared `undefined` with `undefined`); `SpecGroupsTest` builds its catalogue under `// given`; `actors.md`'s "It refuses" reads "The catalogue refuses".
- Agreed, after review: a permission moving between a role and a person's own leaves the enum, and so oasdiff, unchanged, so `clients.sh` compares the list itself. Checked by hand against v1.4.0's released spec: `null` there, the six here, so this merge publishes; the admin spec is `null` on both sides.
- Agreed to leave: nothing refuses a permission declared both as a person's and the admin's. The public enum would drop it while the list kept it, and the client's build would fail on `readonly Permission[]`: loud, and no module does it.
- oasdiff sees only a patch; the api client still publishes, since `scripts/extras.ts` changed (`openapi.md`, Publishing).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/39
<!-- SECTION:FINAL_SUMMARY:END -->
