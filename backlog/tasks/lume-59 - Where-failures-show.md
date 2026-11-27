---
id: LUME-59
title: Where failures show
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-58
type: feature
project: lume-console
ordinal: 59000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/errors.md, forms.md; designs #page-not-found, #unreachable

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A refusal tied to a field shows under it; one that isn't, and an action with no answer or a 5xx, show in FormAlert, with the reference when the API gave one
- [ ] #2 An address that isn't a page shows #page-not-found; no answer when Console opens shows #unreachable
- [ ] #3 Each code's text comes through textFor, as patterns/errors.md says
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
