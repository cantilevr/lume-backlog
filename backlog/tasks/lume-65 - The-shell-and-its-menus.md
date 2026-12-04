---
id: LUME-65
title: The shell and its menus
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T11:17:28Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-63
type: feature
project: lume-console
ordinal: 65000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/shell.md, language.md; designs #account-menu, #person-menu, #toast-language, #page-failed, #page-bug; patterns/errors.md

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The shell (sidebar and top bar, with the account menu) shows around every page in an account as designed; a page that fails to load shows #page-failed, and a bug in a page #page-bug, inside the shell
- [ ] #2 The person menu signs you out, back to /sign-in, and changes your language through PATCH /identity/me, with the toast when it fails
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
