---
id: LUME-47
title: Generate the clients
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-46
type: chore
project: lume-api
ordinal: 47000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/platform/web/openapi.md "The clients"
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The build generates @cantilevr/lume-api-client and @cantilevr/lume-api-admin-client with Orval from their groups of the spec: the types, one function per operation id, and a Zod schema per request
- [ ] #2 Each exports `Permission` and `permissionOf` by operation id, written by the script from the security scopes, and its refusal codes, with a test reading them
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
