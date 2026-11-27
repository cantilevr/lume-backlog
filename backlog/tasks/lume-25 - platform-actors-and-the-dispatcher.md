---
id: LUME-25
title: 'platform: actors and the dispatcher'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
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
- [ ] #1 A use case runs only when the actor holds its permission; otherwise 403 with the code in errors.md; until identity exists, DenyingPermissionGate refuses everything
- [ ] #2 A use case of a product the account has off is refused; until account exists, NoProductGate says no account has any product
- [ ] #3 Anonymous, Person, Admin and System actors, and the moment, reach CurrentCall as platform/security/actors.md says; every use case declares its permission, checked by the compiler
- [ ] #4 Each operation's permission is written into the spec as its security scope, and every permission into the `Permission` enum schema
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
