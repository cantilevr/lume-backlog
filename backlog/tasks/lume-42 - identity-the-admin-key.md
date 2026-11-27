---
id: LUME-42
title: 'identity: the admin key'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-41
type: feature
project: lume-api
ordinal: 42000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/patterns/authentication.md "The admin key", modules/identity/security.md, docs/configuration.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 /admin/... accepts a request whose X-Api-Key's SHA-256, in lowercase hex, equals `lume.admin.api-key-hash`, and answers 401 auth.required otherwise
- [ ] #2 The key is refused everywhere outside /admin/...
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
