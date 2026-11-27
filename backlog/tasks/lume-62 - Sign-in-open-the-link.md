---
id: LUME-62
title: 'Sign in: open the link'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-61
type: feature
project: lume-console
ordinal: 62000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/pages/sign-in.md, patterns/testing.md; designs #sign-in-signing, #sign-in-dead, #sign-in-failed

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Opening /sign-in#token=... removes the token from the address before sending it, sends it once, clears the cache and goes to /, checked by a page test until LUME-64 builds /
- [ ] #2 Signing you in (spinner after 300 ms), the link no longer works, and couldn't sign you in show as designed, in both languages, each covered by a page test
- [ ] #3 An end-to-end test signs in from the email's link
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
