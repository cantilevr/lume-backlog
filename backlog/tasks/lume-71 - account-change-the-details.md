---
id: LUME-71
title: 'account: change the details'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-70
type: feature
project: lume-api
ordinal: 71000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4: Account details.

Built from: lume-api docs/modules/account/use-cases/change-account-details.md, modules/platform/web/changes.md, patterns/commands.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 PATCH /accounts/{accountId} changes the name and the WhatsApp contact for an owner; `whatsapp: null` removes it
- [ ] #2 It carries the version the client read; a stale one answers 409 conflict.stale
- [ ] #3 An invalid value is refused on its field with the codes in use-cases/change-account-details.md
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
