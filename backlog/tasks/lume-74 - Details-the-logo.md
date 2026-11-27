---
id: LUME-74
title: 'Details: the logo'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-73
type: feature
project: lume-console
ordinal: 74000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5: The logo.

Built from: lume-console docs/pages/details.md; designs #logo-none, #logo-uploading, #logo-done, #logo-too-large, #logo-wrong-type, #logo-failed, #logo-stale, #logo-remove, #logo-removing, #logo-remove-failed

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

This task closes the slice. Check, in production: a logo uploaded in Console is served from files.lumeserve.com on the home.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner picks a logo, sees its preview, saves it and removes it, and the home shows it
- [ ] #2 The logo's states on the details page show as designed, in both languages, and an end-to-end test changes the logo
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
