---
id: LUME-63
title: Access
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-62
type: feature
project: lume-console
ordinal: 63000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/access.md, errors.md, conventions.md "Rules lint enforces"; designs #toast-access, #no-access

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Permissions reach the screen only through platform/access, from GET /accounts/{accountId}
- [ ] #2 Actions go through useAction, whose permission takes only a value from permissionOf, and lint refuses anything else
- [ ] #3 A 403 access.denied on a call reloads the account and checks the route again, with #toast-access; a page you may not open shows #no-access. Product-off (#product-off) waits for the first product module, Cellar
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
