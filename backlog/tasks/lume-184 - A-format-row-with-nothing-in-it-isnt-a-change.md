---
id: LUME-184
title: A format row with nothing in it isn't a change
status: Done
assignee: []
created_date: '2026-12-11T01:06:01Z'
updated_date: '2026-12-11T08:29:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-183
type: bug
project: lume-console
ordinal: 117300
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Found on Add a wine, with nothing typed: "Add a format" turns Save on, and Cancel then asks "Discard your changes?", though there is nothing to lose. The form pattern (`docs/patterns/forms.md`) says a form that adds keeps Save off until something's typed, and adding an empty row isn't typing; Save would only get "Enter the price.".

Agreed in chat (2026-12-11): a format row with nothing entered (no size, after LUME-183, no price and no label) isn't a change, so it turns no Save on, shows no Discard and doesn't ask before leaving. It is still sent, and refused, if the seller saves other changes with it.

The rule belongs to the form's change counting, so the wine's page (LUME-145) gets it too: there, adding a format and entering nothing shows no Discard.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 On Add a wine, adding a format and entering nothing leaves Save off, and Cancel leaves without asking.
- [x] #2 Choosing a size, or typing a price or a label, in the added row turns Save on and makes leaving ask first.
- [x] #3 Removing a row that had something in it is still a change.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The rule is the form's, as agreed on 2026-12-11: generic, in `useLumeForm`'s change counting, so every form with a list gets it, the wine's page (LUME-145) included.

- When counting changes, `comparable` leaves out of any list an item with nothing in it: an object whose every value is `null`, `undefined`, blank text, or such an object itself. A format row added with no size, price or label is `{}`, so a list of the starting row and it compares equal to the starting row alone.
- It applies to counting only, never to what's sent: `preparedValues` still sends the row, so a save of other changes is refused, "Choose the size.".
- Removing a row that held something still changes the list.
- `docs/patterns/forms.md` (Checking) says it.

Tests in `use-lume-form.test.tsx`, "useLumeForm, adding": the adding form gets a `FormatsField` when given starting formats, as Add a wine's.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- A form that sends a patch (`edits` without `sends: 'whole'`) wouldn't send a list whose only change is an empty item, since it sends changed fields only. No such form has a list of objects today: the wine's page sends the whole wine.
- A row whose price or label was typed and then emptied holds `null` there, so it counts as empty again.
- Picking Other in an added row and entering nothing is no change either: Other isn't a size, and nothing is in the values.
- Review: `isEmpty` is named `isEmptyItem`, apart from `isNothing`, which also decides what's sent; `forms.md` says such a row is still checked, and refused, with other changes (it's refused before sending); the tests check Save alone, since leaving on `isChanged` is `lume-form.test.tsx`'s.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/40
<!-- SECTION:FINAL_SUMMARY:END -->
