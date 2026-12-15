---
id: LUME-228
title: Console links the terms, privacy policy and DPA
status: To Do
assignee: []
created_date: '2026-12-15T00:44:21Z'
labels:
  - console
milestone: m-3
dependencies:
  - LUME-227
type: feature
project: lume-console
ordinal: 186000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-console `pages/sign-in.md` (the `acceptTerms` line under the card, its links from `platform`'s `legalUrl`), `patterns/shell.md` (the person menu's `terms`, `privacy` and `dataProcessingAgreement`). Designs: `#sign-in`, `#shell-person-menu`.

This task closes the slice. Check, in production: lumeserve.com and each text open in both languages, with the security headers, and from Console; mail to the contact address reaches you.

Docs to update: doc-8, where the legal texts are linked.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Under the sign-in card, a line says signing in accepts the terms and the DPA, and links them and the privacy policy
- [ ] #2 The person menu links the terms, the privacy policy and the DPA, between the language and Sign out
- [ ] #3 Each link opens its text on lumeserve.com, in a new tab, in Console's language
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
