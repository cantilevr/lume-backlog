---
id: LUME-111
title: lume-api takes the admin key in Lume-Api-Key
status: Done
assignee: []
created_date: '2026-12-03T01:15:52Z'
updated_date: '2026-12-08T16:45:00Z'
labels:
  - cli
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The admin endpoints take their key in X-Api-Key (AdminCalls, the admin spec's adminKey scheme). lume's other headers are Lume-Trace-Id and Lume-Occurred-At, and RFC 6648 retires the X- prefix. Only lume-cli calls the admin endpoints, so the header is renamed outright, with no period taking both: lume-cli sends the new name in its own task, and both reach production together when their milestone lands.

Built from: lume-api src/main/kotlin/com/lumeserve/api/platform/security/AdminCalls.kt, openapi-admin.json; docs/patterns/authentication.md, docs/modules/identity/security.md, docs/modules/platform/web/openapi.md, docs/modules/account/use-cases/invite-owner.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 An admin call with the key in Lume-Api-Key is let in, and one with it only in X-Api-Key is refused as without a key
- [x] #2 The admin spec's adminKey scheme names Lume-Api-Key, and so does the published admin client
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `AdminCalls.KEY_HEADER` becomes `Lume-Api-Key`, outright, with no period taking both. `ApiKeyFilter`, `StrayApiKeyFilter`, the spec's `adminKey` scheme (`PermissionsInSpec`) and the tests' `AdminKey.HEADER` all read it, so the admin chain takes the key only there, and the everything-else chain refuses a stray `Lume-Api-Key`.
- `openapi-admin.json` is regenerated (`./gradlew test -PwriteOpenApi`): its `adminKey` scheme names `Lume-Api-Key`. The admin client gets no new export; it republishes from the new spec.
- Tests: `AdminKeyTest` gains a test that the key sent only in `X-Api-Key` is refused with `auth.required`; `CorsTest`'s example of a disallowed header and the mutator test's example header move to `lume-api-key` / `Lume-Api-Key`.
- Docs: `patterns/authentication.md`, `modules/identity/security.md`, `modules/platform/web/openapi.md`, `modules/account/use-cases/invite-owner.md`.

**Merge together with cantilevr/lume-cli#7 (LUME-112)**: lume-cli stops working against an API that takes only the other header.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The generated admin client carries no header name (Orval doesn't emit security schemes); lume-cli writes the header itself in `configure`. So criterion #2 holds through the spec, which the client is built from, as agreed.
- oasdiff sees the change as breaking: against v1.8.6's `openapi-admin.json`, `oasdiff changelog` reports `api-security-component-api-key-name-changed` at level 3 (the scheme's key name changed from `X-Api-Key` to `Lume-Api-Key`). The `version` job doesn't run on a pull request into `main`, so CI here doesn't show it; whether it needs the `breaking-change` label, and so a major version, is left to the user.

- Criterion #2's "and so does the published admin client": the generated client carries no header name (Orval drops security schemes), so, as agreed with the user, the criterion is met by the admin spec naming Lume-Api-Key; the client republishes from that spec. lume-cli writes the header itself (lume-cli#7).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/52
<!-- SECTION:FINAL_SUMMARY:END -->
