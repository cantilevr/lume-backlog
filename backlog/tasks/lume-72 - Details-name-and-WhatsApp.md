---
id: LUME-72
title: 'Details: name and WhatsApp'
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-71
type: feature
project: lume-console
ordinal: 72000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4: Account details.

Built from: lume-console docs/pages/details.md, patterns/forms.md; designs #details, #details-changed, #details-errors, #details-saving, #details-saved, #details-stale, #details-failed, #details-leave, #details-read-only, #skeleton-details

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

This task closes the slice. Check, in production: a name and WhatsApp edit in Console shows on the home, and the new name in `lume accounts list --json`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Saving the name and WhatsApp shows them on the home
- [ ] #2 A refusal shows on its field; leaving with unsaved changes asks first
- [ ] #3 The details page's states for these fields show as designed, in both languages, and an end-to-end test changes the details
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
