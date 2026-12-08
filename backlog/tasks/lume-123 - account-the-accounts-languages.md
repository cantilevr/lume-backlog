---
id: LUME-123
title: 'account: the account''s languages'
status: To Do
assignee: []
created_date: '2026-12-08T15:25:04Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-122
type: feature
project: lume-api
ordinal: 98000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from account `domain.md`, `persistence.md`, `application.md` (`AccountSummary.languages`) and `use-cases/get-account.md`. The column, `Account.languages`, and the field on `AccountSummary` and `AccountResponse`. No endpoint changes them yet (Languages).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every account, those opened before included, has `["pt"]`.
- [ ] #2 `GET /accounts/{accountId}` answers `languages`.
- [ ] #3 The database refuses an empty list, a language twice, or a language other than pt or en.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
