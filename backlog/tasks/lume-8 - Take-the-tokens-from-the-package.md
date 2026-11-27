---
id: LUME-8
title: Take the tokens from the package
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-7
type: chore
project: lume-designs
ordinal: 8000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-designs README.md "What a design is"; lume-tokens docs/README.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The page designs import @cantilevr/lume-tokens' tokens.css, and the email designs its TypeScript module, instead of their copied values, and look the same
- [ ] #2 The email designs' buttons use `size.controlTouch`, 44px
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
