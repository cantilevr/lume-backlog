---
id: LUME-265
title: 'identity and account: their own model, and their words in messages/'
status: To Do
assignee: []
created_date: '2026-12-15T14:39:23Z'
updated_date: '2026-12-17T16:37:33Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/feature-models

lume-cellar's features each have a `model/`: lume-cellar's own types for what the feature shows, the contract between `api/` and `components/`, so a component never depends on the API client's types (LUME-208, lume-cellar `docs/patterns/layout.md`). Console's `api/` instead re-exports the client's types under its own names (`export type Account = AccountResponse`, `LanguagesChange = ChangeLanguagesRequest`), and components and pages use them (`account-logo.tsx`, `languages-page.tsx`), so a change to the API's answers reaches every part that draws them.

Console keeps calling `api/`'s hooks from its components and pages, as a client-only app on TanStack Query does (the upload fields run their whole flow through them); the hooks take and return the feature's `model/` types, mapped in `api/`. Each feature's words move from `locales/` to `messages/`, the name lume-cellar gives them.

The first of three: identity and account, with the rename; LUME-266 does cellar, and LUME-267 has lint enforce the boundaries and Console's docs describe them.

Not part of Cellar: Shared catalogue.

Built from lume-console `docs/patterns/features.md`, `docs/patterns/language.md`, `docs/patterns/testing.md` (a hook's test); lume-cellar `docs/patterns/layout.md` and `docs/conventions.md` (Rules lint enforces).

Docs to update: none; Console's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every feature's and the shell's words live in `messages/`, and Console shows the same words in both languages
- [ ] #2 identity's and account's `api/` hooks take and return their feature's `model/` types, mapped from the client's answers, and so does what account's `index.ts` gives the shell and cellar
- [ ] #3 In identity and account, the API client's types appear only in `api/`; components and pages take their types from `model/`
- [ ] #4 Every page behaves as before: the page tests and the end-to-end tests pass unchanged, and each hook's test checks what it maps
- [ ] #5 Console's docs name `messages/` for a feature's words
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
