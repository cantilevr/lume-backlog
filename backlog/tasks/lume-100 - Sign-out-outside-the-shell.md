---
id: LUME-100
title: Sign out outside the shell
status: To Do
assignee: []
created_date: '2026-12-07T13:41:13Z'
labels:
  - console
dependencies: []
priority: high
type: bug
project: lume-console
ordinal: 83000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Someone in no account can't sign out: the bar outside the shell shows only lume and your email, and No account has no Sign out, though the designs and Console's docs have both. LUME-64 left them to LUME-65, which added Sign out only to the shell's person menu.

Built from: lume-console docs/pages/choose-account.md, no-account.md; docs/patterns/errors.md (the account pages); designs #choose-account, #no-account, #account-no-access, #account-failed

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

High: it takes the urgent-fix path (doc-6), on an integration branch of its own from main.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The bar outside the shell (choosing an account, No account, no access to an account, an account that couldn't load) has a ghost Sign out button with its icon, after your email, as designed, in both languages
- [ ] #2 No account has an outline Sign out button under its text, as designed
- [ ] #3 Signing out from either ends the session, forgets the last account opened, and leads to sign-in, as the person menu's Sign out does; a failure shows the same toast
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
