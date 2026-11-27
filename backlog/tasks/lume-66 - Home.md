---
id: LUME-66
title: Home
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-65
type: feature
project: lume-console
ordinal: 66000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/pages/home.md; designs #home, #home-read-only, #home-nothing-set, #home-one-account, #skeleton-home

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

This task closes the slice. Check, in production: the owner invited in slice 1 opens the email's link, is signed in and lands on their account's home; signing out works.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 As an owner, without account:details:change, nothing set yet, and in one account only show as designed, in both languages, with the home's skeleton while loading
- [ ] #2 The WhatsApp contact is formatted as +351 912 345 678; "Edit details" links to the details page's address, which LUME-72 builds
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
