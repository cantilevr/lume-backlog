---
id: LUME-43
title: 'account: the module'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-42
type: feature
project: lume-api
ordinal: 43000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/patterns/modules.md, patterns/tenancy.md, modules/shared/values.md; modules/account/README.md, domain.md, application.md, persistence.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The account module has its table with row-level security, and AccountPermissions declares every permission in account/application.md
- [ ] #2 AccountApi.get returns name, logo URL, WhatsApp and products
- [ ] #3 Its ProductGate and AccountDirectory replace NoProductGate and NoAccountDirectory
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
