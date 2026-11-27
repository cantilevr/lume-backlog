---
id: LUME-67
title: 'account: turn products on and off'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-66
type: feature
project: lume-api
ordinal: 67000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3: Products and the admin list.

Built from: lume-api docs/modules/account/use-cases/turn-product-on.md, turn-product-off.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 PUT and DELETE /admin/accounts/{accountId}/products/{product} turn a product on and off, and repeating either changes nothing
- [ ] #2 ProductGate refuses a product's use cases once it's off
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
