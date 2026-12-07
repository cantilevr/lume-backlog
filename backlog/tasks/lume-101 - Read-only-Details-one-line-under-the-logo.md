---
id: LUME-101
title: 'Read-only Details: one line under the logo'
status: To Do
assignee: []
created_date: '2026-12-07T13:41:21Z'
labels:
  - console
dependencies: []
priority: high
type: bug
project: lume-console
ordinal: 84000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Without permission to change the details, the Details page draws two lines in a row under the logo: the form's separator, then the description list's own top border (`DescriptionList`'s `border-t pt-6`). The design has one.

Built from: lume-console docs/pages/details.md (Without permission to change); design #details-read-only

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

High, with LUME-100: on the same urgent-fix integration branch.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Without permission to change the details, one line separates the logo from the name and WhatsApp, as designed; Home's description list keeps its top border
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
