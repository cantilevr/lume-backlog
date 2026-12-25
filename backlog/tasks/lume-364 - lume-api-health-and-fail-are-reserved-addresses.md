---
id: LUME-364
title: 'lume-api: health and fail are reserved addresses'
status: Done
assignee: []
created_date: '2026-12-23T03:01:15Z'
updated_date: '2026-12-25T19:10:00Z'
labels:
  - cellar
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Add `health` and `fail` to `PublicAddress.RESERVED`. lume-cellar is to serve its health and failure paths as `/health` and `/fail`, without the underscore (`%5F` folders) it uses today. Next.js routes a static path before `[address]`, so a seller holding either word would never reach their catalogue.

lume never reserves a word an account already holds (LUME-229): before merging, check that no account holds `health` or `fail`.

Integration branch: chore/plain-health-and-fail-paths

Docs to update: lume-api `docs/modules/account/domain.md`, the reserved words in `PublicAddress`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Claiming health or fail, in any case, is refused on address with account.address.reserved
- [x] #2 Before merging, no account holds health or fail
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add `health` and `fail` to `PublicAddress.RESERVED`. `PublicAddress.of` lowercases before it checks, so any case is refused with `account.address.reserved`.
- Cover both words, in mixed case, in `PublicAddressTest`, beside the words already there.
- Add both to the reserved words in `docs/modules/account/domain.md`.
- Before merging, check that no account holds either word: a stored address is read back through `PublicAddress.of`, so an account holding one would stop loading.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The admin API doesn't return an account's address, so the check for holders combines two reads: the public seller endpoint, which answers 404 when no account with Cellar on has the address, and the account list, which shows whether any account has Cellar off.
- `chore/plain-health-and-fail-paths` didn't exist in this repo; it was created from `main`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/153
<!-- SECTION:FINAL_SUMMARY:END -->
