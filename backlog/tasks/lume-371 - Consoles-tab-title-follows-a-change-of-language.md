---
id: LUME-371
title: Console's tab title follows a change of language
status: In Progress
assignee: []
created_date: '2026-12-21T01:48:07Z'
updated_date: '2026-12-25T19:01:00Z'
labels:
  - console
dependencies: []
type: bug
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Changing your language from your menu, or from the languages under the connect page's card, switches the page at once but leaves the tab's title in the old language until the next page opens: `useChangeMyLanguage` changes i18next and sends Change my language, but nothing runs the routes' `head()` again, which write the title with `i18next.t`. The sign-in page's languages don't have this, since they `router.invalidate()` after switching. `language.md` says the pages switch at once on a change. Found while building LUME-311.

Integration branch: bug/tab-title-language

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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `useChangeMyLanguage` calls `router.invalidate()` whenever it switches the language, so the routes' `head()` runs again and writes the title: on choosing, and on switching back when the call fails. Both your menu and the connect page's links use this hook, so one change covers both.
- Invalidating also runs the signed-in routes' loading of you again, which sets the language from you in the cache. So the choice is put in the cache with the switch, and put back if the call fails; otherwise the page would return to the old language until the API answered.
- A 401 still leaves the title to the sign-in page the session's end opens.
- Tests: the title from your menu and from the connect page while the call is still out, and back in the old language when it fails.
- `docs/patterns/language.md` and `docs/patterns/data.md` say so.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
None yet.
<!-- SECTION:NOTES:END -->
