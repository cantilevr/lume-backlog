---
id: LUME-185
title: 'Forms: an error appears on leaving or Save, and goes as you type'
status: To Do
assignee: []
created_date: '2026-12-11T09:57:58Z'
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
- [ ] #1 Before a form is first saved, leaving a field checks it. Typing in a field with no error shows none until the field is left.
- [ ] #2 Save checks every field. Afterwards, a field showing an error is checked again as you type, so the error changes or goes once fixed.
- [ ] #3 Adding or removing a format shows no error on a field not yet left, and every error already showing stays on the row it moved with.
- [ ] #4 A refusal from the API under a field stays through adds, removes and leaving the field, until the field is changed or the form is saved again.
- [ ] #5 Two formats alike are still refused when the second one's label is left, or on Save. The refusal goes once they're told apart, by a change or by removing one.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
