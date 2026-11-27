---
id: LUME-41
title: 'identity: permissions'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-40
type: feature
project: lume-api
ordinal: 41000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/identity/application.md, modules/platform/security/actors.md, patterns/permissions.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 IdentityApiImpl replaces DenyingPermissionGate: `allows` grants what the actor's own list holds, and for a person what their role in the account grants, read on every check
- [ ] #2 `granted` lists every permission the role grants there, spelled out; admin, system and person permissions are never in it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
