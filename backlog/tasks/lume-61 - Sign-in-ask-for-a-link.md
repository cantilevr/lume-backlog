---
id: LUME-61
title: 'Sign in: ask for a link'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-60
type: feature
project: lume-console
ordinal: 61000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/pages/sign-in.md; designs #sign-in, #sign-in-unknown, #sign-in-invalid, #sign-in-ended, #sign-in-check, #sign-in-check-ready, #link-request-failed

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Ask, unknown email, invalid email, session ended (/sign-in?ended), check your email, check after the minute, too soon and couldn't send show as designed, in both languages
- [ ] #2 "Send again" counts down from 60 seconds or Retry-After; "Use a different email" goes back with the address kept
- [ ] #3 Signed in already, /sign-in sends you to /, checked by a page test until LUME-64 builds /
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
