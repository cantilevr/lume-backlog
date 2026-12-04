---
id: LUME-64
title: Routing, choosing an account, and No account
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T11:17:28Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-87
type: feature
project: lume-console
ordinal: 62600
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/routing.md, errors.md; pages/choose-account.md, no-account.md; designs #choose-account, #no-account, #skeleton-accounts, #account-no-access, #account-failed

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

The account's query lives in `platform/access` (agreed), since `useAccess` (LUME-63) reads it too; `features/account`'s `useAccount` uses it.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 / sends you to your account's home when you're in one; when you're in several, to the last one you opened in this browser if you're still in it, otherwise /accounts; to No account when you're in none. The last account is kept in localStorage, and clearing it on sign-out is checked by a unit test until LUME-65 adds sign-out
- [ ] #2 The choose-account page and No account show as designed, in both languages, with the accounts' skeleton while loading; a test covers the picker with two accounts
- [ ] #3 The account's own load shows "No access to this account" on 403, 404 or a bad id, and "This account couldn't load" with "Try again" on no answer or a 5xx
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
