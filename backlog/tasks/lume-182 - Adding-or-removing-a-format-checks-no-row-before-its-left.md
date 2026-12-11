---
id: LUME-182
title: Adding or removing a format checks no row before it's left
status: Done
assignee: []
created_date: '2026-12-11T01:05:42Z'
updated_date: '2026-12-11T01:35:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies: []
type: bug
project: lume-console
ordinal: 117100
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Found on Add a wine, with nothing typed: one click on "Add a format" shows "Enter the price." under both rows, the untouched starting row included, and "This format is already listed." under the new row's label, since both rows are 750 ml with no label. The form pattern (`docs/patterns/forms.md`, Checking) checks a field when it is first left, then as you type; here every row is checked the moment the list changes.

The cause: the form runs in react-hook-form's `onTouched` mode, and in that mode `useFieldArray` runs the resolver on the whole `offers` list after an append or a remove and sets every row's errors, `useLumeForm`'s `checks` (`duplicateOffers`) included.

The fix in `FormatsField` also serves the wine's page (LUME-145), which reuses it.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Adding a format shows no error on any row: a row's price and label are checked when first left, or on Save.
- [x] #2 Removing a format shows no error on a row whose fields haven't been left.
- [x] #3 Two rows alike are still refused when the second row's label is left, or on Save, and the refusal goes once the rows are told apart.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The cause, in react-hook-form 7.92: after an `append` or a `remove`, `useFieldArray` runs the resolver on the whole `offers` list, unless the form checks on blur or on submit, and puts every row's errors in place, those of rows never left included. Under `onTouched` that's every add and remove.

In `FormatsField`, an add or a remove first notes which of the rows' fields show an error, as the action leaves them (react-hook-form moves errors and touched fields with the rows). When that list check's errors arrive, any error on a row's field that hasn't been left, and wasn't showing, is cleared. So:

- a field's error still shows once it's been left, and on Save, as the form pattern says;
- an error already showing, as one from a Save, stays, on the row it moved with;
- the list's own error (`offers`, such as too many) is left as it is.

`useLumeForm`'s mode and the resolver stay as they are, so every other form, and Save, check as before. `docs/patterns/forms.md` (`FormatsField`) says it.

Tests, in `formats-field.test.tsx`: one per criterion, failing first.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- A second cause: `append` focuses the new row's first field by default, its price; `FormatsField` then moves focus to the size, so the price was left and checked at once. `append` now passes `shouldFocus: false`, since `FormatsField` places focus itself.
- The note of what showed lives only for the list check react-hook-form runs after the action: from `offers` being validated until its errors land (or it ends with none changed). Kept longer, it would clear a Save's or the API's refusal of a field not yet left; a test covers that.
- Review found that `useDuplicatesGoOnceFixed` re-checked refused labels on the list's own add or remove; that check overlapped the list's and ended the note early, so with a duplicate refused, adding or removing a row still showed errors on rows not left. It now follows only a change inside a row (`offers.`), which is all it needs, since the list's check re-checks every row; and the note waits until `offers` is no longer validating at all.
- The API's refusal of a row's field still goes when a row is added or removed, as on `cellar/catalogue`: react-hook-form's list check replaces the list's errors with the schema's. This task doesn't change it; `forms.md` says only a Save's check is kept.
- `forms.md` names the order of react-hook-form 7 this relies on, which the tests would catch changing.
- The tests wait for the list check to end through a probe that shows `formState.isValidating`, so "no error" is checked once the work that would show one has settled.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/37
<!-- SECTION:FINAL_SUMMARY:END -->
