---
id: LUME-371
title: Console's tab title follows a change of language
status: Done
assignee: []
created_date: '2026-12-21T01:48:07Z'
updated_date: '2026-12-25T19:33:00Z'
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
- [x] #1 Changing your language from your menu changes the tab's title to the new language at once
- [x] #2 Changing it from the languages under the connect page's card does the same
- [x] #3 When Change my language fails and the page switches back, the title is back in the old language too
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `DocumentTitle`, in `app/`, takes the place of TanStack Router's `HeadContent` in the root route. It picks the same route `HeadContent` would, the last one shown that has a title, and calls that route's `head()` as it draws, so the title is drawn again when the language changes, like any other text.
- `useChangeMyLanguage` doesn't change: it already switches the language on choosing, and back when the call fails.
- Tests: the title from your menu, before the call answers and once it fails; from the connect page's links, on Ask and on Gone; and `DocumentTitle`'s own.
- `docs/patterns/language.md`, `accessibility.md` and `features.md` say so.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The first version called `router.invalidate()` on each switch, as the sign-in page does. Review found that this also reloads the page's data: with the API unreachable, Agents became an error page, and Details could lose an unsaved edit; Gone and No access showed their loading state for about 500 ms before the title changed. Agreed with Diogo to redraw the title instead.
- The router keeps the title it computed when a route loaded, and has no way to run `head()` again without loading, so `DocumentTitle` calls it itself, with a cast for its type.
- `DocumentTitle` draws only a title. Every `head()` gives only that today; one that gave another tag would need it drawn too.
- The sign-in page's `LanguageLinks` still calls `router.invalidate()`, which the title no longer needs. Left as it is, outside this task.
- `DocumentTitle` also stops at a match the router marks `_notFound`, as `HeadContent` does: without it, going Forward from Wines to an address in Cellar that isn't a page crashed. `test/app/document-title.test.tsx` covers it.
- On a 401 while changing language, the title is briefly without the account's name, until `/sign-in` draws. Left as it is.
- The e2e "adds a wine with two formats" failed once in WebKit, on `5c06215`, and passed on `f47ff4d`. The API's log has no request to add the wine, so its page never opened. The cause isn't known. The form's steps, run 1,922 times in WebKit against a mocked API, failed 3 times both with this change and without it, each before Save.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/89
<!-- SECTION:FINAL_SUMMARY:END -->
