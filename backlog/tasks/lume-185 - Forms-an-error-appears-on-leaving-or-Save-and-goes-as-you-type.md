---
id: LUME-185
title: 'Forms: an error appears on leaving or Save, and goes as you type'
status: Done
assignee: []
created_date: '2026-12-11T09:57:58Z'
updated_date: '2026-12-11T10:41:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies: []
type: feature
project: lume-console
ordinal: 117400
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Forms check a field when it's first left, then as you type, using react-hook-form's `onTouched` mode (`docs/patterns/forms.md`, Checking). That mode has two costs.

- Adding or removing a format makes react-hook-form check the whole `offers` list and replace its errors. LUME-182 works around this with about 50 lines that depend on the order react-hook-form sends its updates in. The API's refusal of a row's field still disappears unfixed (found in LUME-182's review).
- Once a field has been left, typing re-checks it, so an error can appear mid-typing. Retyping a vintage shows "Enter a year from 1800 to next year." at "2", "20" and "201", and a screen reader announces each one, since field errors are alerts.

Agreed in chat on 2026-12-11. The alternatives were keeping `onTouched` and its workaround, skipping the list check through react-hook-form's private state, and checking only on leaving. The decision:

- An error appears only when its field is left before the form is first saved, or on Save.
- A field showing an error is checked again as you type, so the error changes, or goes once it's fixed ("reward early, punish late").
- react-hook-form checks nothing else: blur mode, with nothing re-checked by it after a Save (`reValidateMode: "onSubmit"`). So it no longer checks the whole list on an add or remove, and LUME-182's workaround goes.
- Leaving a field with no error after a Save doesn't check it; the next Save does. Re-checking on leaving after a Save was weighed and not taken: it clears an API refusal when its field is left unchanged, unless API errors are marked and put back by hand.

`forms.md` (Checking) states the new rule: "Until the form is first saved, leaving a field checks it. Save checks every field. An error is checked again as you type, so it goes once it's fixed." Every form changes; the wine's page (LUME-145) builds on it.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Before a form is first saved, leaving a field checks it. Typing in a field with no error shows none until the field is left.
- [x] #2 Save checks every field. Afterwards, a field showing an error is checked again as you type, so the error changes or goes once fixed.
- [x] #3 Adding or removing a format shows no error on a field not yet left, and every error already showing stays on the row it moved with.
- [x] #4 A refusal from the API under a field stays through adds, removes and leaving the field, until the field is changed or the form is saved again.
- [x] #5 Two formats alike are still refused when the second one's label is left, or on Save. The refusal goes once they're told apart, by a change or by removing one.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `useLumeForm` moves from react-hook-form's `onTouched` to `mode: "onBlur"` with `reValidateMode: "onSubmit"`. A field is checked when it's left until the form is first saved, every field is checked on Save, and react-hook-form checks nothing else. In these modes `useFieldArray` doesn't check the whole list after an add or a remove.
- A new hook in `useLumeForm` watches changes: a field that shows an error is checked again as you type, so the error changes or goes once it's fixed. It uses only `watch`, `getFieldState` and `trigger`. Every field writes through `useController`, so every change arrives as a `change` event under the field's name.
- `FormatsField` loses `useRowsCheckedOnceLeft`, the snapshot that cleared what the list's check gave to fields not yet left. After a remove, it checks again only the labels refused as duplicates, since removing one of two alike tells them apart. A change inside a row still checks them again, as now.
- With nothing checking the list, an API refusal on a row stays through adds, removes and leaving its field, until the field changes or the form is saved again.
- Tests: the timing of the checks in `use-lume-form.test.tsx` (before and after a Save, with typing and leaving), an API refusal kept through add, remove and leaving in `formats-field.test.tsx`, and the existing tests that expected an error to appear while typing in a field already left are changed to the new rule.
- Docs: `docs/patterns/forms.md`, Checking (the new rule), `FormatsField` (no clearing after the list's check, and what re-checks a duplicate) and the states table (how long a refusal stays); `docs/pages/add-wine.md`, a size left without one is refused before Save.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- React-hook-form's `useFieldArray` checks the whole list after an add or a remove unless the form checks on blur before a Save and, after one, re-checks on Save only (its effect's condition in react-hook-form 7). Here both hold, so it checks nothing on add or remove, and the snapshot LUME-182 kept to clear that check's errors goes, with its reliance on react-hook-form's update order.
- With nothing re-checking the list, a refused duplicate must be checked again after a remove. React-hook-form announces an add or a remove to `watch` under the list's own name, `offers`, so `useDuplicatesGoOnceFixed` now listens to it as well as to changes inside a row. No `changeRows` wrapper is needed.
- The as-you-type check reads the error a field shows (`getFieldState(name).error`, the one `useController` draws), so a translated label's error under `label.pt` counts as its field's. Every field writes through `useController`, so every typed change comes as a `change` event under its field's name; `setValue` calls, as picking a size, don't, and already ask for their own check where they need one.
- A Save that goes through resets the form from its answer (`reset`), which clears react-hook-form's "submitted", so leaving a field checks it again until the next Save.
- From a fresh review: two refusals don't stay until their field changes, and both arise only when Console and the API disagree, so they're documented, not coded. A refusal of the whole list (`listing.offers.too_many`, possible only if the API's limit falls below Console's 20) stays through adds and removes until the next Save, where `onTouched`'s list check used to clear it. And the API's own `listing.offer.duplicate` is checked again by Console's rule on any change to the rows, a row added or removed included, as it already was for a change inside a row; it goes if Console doesn't count the rows as alike. `forms.md`'s states table says both.
- Leaving a field checks it again once the form starts again: from a Save's answer, on Discard, or on Load the latest, each a `reset`.
- Mutation-checked: dropping the as-you-type hook, not re-checking duplicates on add or remove, `onTouched`, `reValidateMode: "onBlur"`, and re-checking any field once left instead of one with an error each fail the tests below.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/41
<!-- SECTION:FINAL_SUMMARY:END -->
