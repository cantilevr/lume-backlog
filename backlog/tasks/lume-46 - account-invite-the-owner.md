---
id: LUME-46
title: 'account: invite the owner'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-45
type: feature
project: lume-api
ordinal: 46000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/account/use-cases/invite-owner.md, web.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 POST /admin/invites with a name, the owner's email, name and language, and products, creates the account and the owner if new, turns on the products and emails the owner
- [ ] #2 Inviting the same email again creates nothing new, turns on any products given, and sends a new link that invalidates the previous one
- [ ] #3 Its refusals answer with the codes in use-cases/invite-owner.md
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
