---
id: LUME-111
title: lume-api takes the admin key in Lume-Api-Key
status: To Do
assignee: []
created_date: '2026-12-03T01:15:52Z'
updated_date: '2026-12-08T15:12:43Z'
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
- [ ] #1 An admin call with the key in Lume-Api-Key is let in, and one with it only in X-Api-Key is refused as without a key
- [ ] #2 The admin spec's adminKey scheme names Lume-Api-Key, and so does the published admin client
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
