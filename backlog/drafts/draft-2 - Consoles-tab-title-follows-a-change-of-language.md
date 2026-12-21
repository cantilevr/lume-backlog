---
id: DRAFT-2
title: Console's tab title follows a change of language
status: Draft
assignee: []
created_date: '2026-12-21T01:48:07Z'
labels:
  - console
dependencies: []
type: bug
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Changing your language from your menu, or from the languages under the connect page's card, switches the page at once but leaves the tab's title in the old language until the next page opens: `useChangeMyLanguage` changes i18next and sends Change my language, but nothing runs the routes' `head()` again, which write the title with `i18next.t`. The sign-in page's languages don't have this, since they `router.invalidate()` after switching. `language.md` says the pages switch at once on a change. Found while building LUME-311.

Not part of Cellar: Agents: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Built from lume-console `docs/patterns/language.md` (You change it in your menu) and `identity`'s `api/use-change-my-language.ts`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Changing your language from your menu changes the tab's title to the new language at once
- [ ] #2 Changing it from the languages under the connect page's card does the same
- [ ] #3 When Change my language fails and the page switches back, the title is back in the old language too
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
