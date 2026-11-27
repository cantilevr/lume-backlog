---
id: LUME-56
title: 'account: my accounts, and one account'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-55
type: feature
project: lume-api
ordinal: 56000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-api docs/modules/account/use-cases/list-my-accounts.md, get-account.md; modules/platform/web/paging.md, patterns/paging.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 GET /accounts lists the signed-in person's accounts (IdentityApi.accountsOf), paged with a cursor: the first paged endpoint
- [ ] #2 GET /accounts/{accountId} returns the account with the caller's permissions there (PermissionGate.granted), and refuses anyone outside it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
