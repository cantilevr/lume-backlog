---
id: LUME-203
title: A wine's texts in a removed language
status: Done
assignee: []
created_date: '2026-12-14T19:53:57Z'
updated_date: '2026-12-14T21:54:00Z'
labels:
  - cellar
  - console
milestone: m-2
dependencies:
  - LUME-202
  - LUME-200
type: feature
project: lume-console
ordinal: 162000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Languages, Choose and remove languages.

Built from `docs/pages/add-wine.md` (a text kept in a removed language; `listing.language.unused`), `docs/pages/wine.md`, `patterns/forms.md` (`TranslatedField`, `FormatsField`'s duplicate check).

A request carries the account's languages only (`add-wine.md`): today `withText` keeps a removed language's text in the value, so it is left out of what's sent, or the API refuses it with `listing.language.unused`; the API keeps it, hidden. `FormatsField`'s duplicate check compares labels in the account's languages only, as the API does (listing `domain.md` lines 131-135), so two formats told apart only by a hidden label are refused before sending, on the row, rather than by the API on `offers`.

This task closes slice 1. Check, in production: an owner adds English in Settings > Languages, makes it the main one, and Add a wine shows a PT and EN switch, English first; a published wine named only in English, after English is removed, is a draft in Wines.

Docs: lume-console `patterns/forms.md` (where a removed language's text is left out of the request; the duplicate check's languages).

Docs to update: doc-4, Cellar's module: a wine back to drafts when its only name's language goes.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A wine named in English, after English is removed, doesn't show its English name and saves without a refusal; adding English back shows it again.
- [x] #2 `listing.language.unused` (another owner removed a language while the form was open) reloads the account, the fields drop that language, and the sentence shows under the field it was on.
- [x] #3 Two formats whose labels differ only in a removed language are refused as alike before sending.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/add-wine.md` (a text kept in a removed language; `listing.language.unused`), `docs/pages/wine.md`, and `patterns/forms.md` (`TranslatedField`, `FormatsField`'s duplicate check). The API side is lume-api's `listing` `domain.md` (a change keeps a hidden language's text; duplicates compare the languages sent).

1. **A removed language's text stays out of the request.** The form keeps every text the wine holds. Values that are hidden stay in it, so counting changes still works. `useAddWine` and `useChangeWine` keep only the account's languages (from the cached account) in `name`, `notes` and each offer's `label`, then send. A text that's left with nothing becomes `null`. The API keeps the hidden text, so adding English back shows it again. A small `inLanguages` helper in `platform/forms/translated-field.tsx` drops a `Texts` object's other languages. A cellar helper applies it to a wine's three translated fields.
2. **`listing.language.unused`.** In both hooks, this refusal reloads the account (`accountQuery`, `staleTime: 0`). The refusal's `params.language` (`en`) is rewritten to the language's name from `platform` ("English"), as `withMissingNamed` does for `cellar.wine.incomplete`. The form shows it under `name.en`, which `TranslatedField` already shows when the account no longer has that language. With the account reloaded, the switch goes and the field drops English. The next Save leaves English out.
3. **`duplicateOffers(offers, name, languages)`** compares labels in the account's languages only. Add a wine and A wine pass `languages`.
4. **Docs.** In `patterns/forms.md`: where a removed language's text is left out, and which languages the duplicate check uses. Also `add-wine.md`'s Milestones paragraph.

Tests:
- Hook tests: the body sent has no hidden language; the refusal reloads the account and names the language.
- `formats-field` test: duplicates are compared in the given languages.
- Page tests:
  - A wine named only in English, with the account in Portuguese: no English name shows, and Save sends none and saves.
  - The same wine with English shows the English name.
  - Add a wine refused with `listing.language.unused`: the switch goes and the sentence shows under Name.
  - Two formats that differ only in a removed language are refused before sending.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The hook is `useWineLanguages`, in `features/cellar/api/use-wine-languages.ts`; the plan only described it as "a cellar helper".
- `afterRefusal` reloads the account with `refetchQueries`, not `useReloadAccount`. `refetchQueries` never throws, so a failed reload can't replace the `listing.language.unused` refusal. This is how `reloadAfterRefusal` already works. Settled in review.
- `textsIn` keeps `undefined` as `undefined`, so a format with no label is still sent without one rather than as `label: null`.
- `add-wine.md` said "saving keeps it" of a text in a removed language. That's true of a change; on Add, the text isn't sent. The user agreed the new wording: "saving a change keeps it; on Add, a text in a removed language isn't sent."
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/62
<!-- SECTION:FINAL_SUMMARY:END -->
