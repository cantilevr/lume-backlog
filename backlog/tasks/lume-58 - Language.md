---
id: LUME-58
title: Language
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-57
type: feature
project: lume-console
ordinal: 58000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/language.md, errors.md, pages/sign-in.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Text comes from i18next namespaces in Portuguese and English, and the language in effect follows patterns/language.md
- [ ] #2 Every refusal code the app client exports at this version has text in both languages, taken from patterns/errors.md "Every code's sentence" and the page docs' Text tables (pages/sign-in.md for identity's), checked by a test
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
