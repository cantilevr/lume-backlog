---
id: DRAFT-4
title: Console's features take the layout lume-cellar's has
status: Draft
assignee: []
created_date: '2026-12-15T14:39:23Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
LUME-208 gave lume-cellar `app/`, `features/<feature>/`, `platform/` and `ui/`, as Console's, and gave each feature a `model/`: the contract between `api/` and `components/`, so components never depend on the API client's types. Console's components and pages import from `api/` today (`account-logo.tsx`, `languages-page.tsx`). This brings Console's features into step: each gets a `model/`, `api/` maps the client's answers into it, and lint enforces the same boundaries as lume-cellar's.

To settle when it's planned: pages still call `api/`'s query hooks, since Console reads in the browser, and only components lose the import, or the hooks move; and whether `locales/` becomes `messages/`, as lume-cellar names it.

Not part of Cellar: Shared catalogue: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Built from lume-console `docs/patterns/features.md` and `docs/conventions.md`; lume-cellar `docs/patterns/layout.md` and `docs/conventions.md` (Rules lint enforces).

Docs to update: none; Console's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A feature's components import its model/, never its api/, and lint refuses the import
- [ ] #2 The API client's types appear only in a feature's api/ and in platform/
- [ ] #3 Console's features.md and conventions.md describe the same layering as lume-cellar's layout.md
- [ ] #4 Every page behaves as before: the existing tests pass unchanged
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
