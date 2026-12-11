---
id: LUME-182
title: Adding or removing a format checks no row before it's left
status: To Do
assignee: []
created_date: '2026-12-11T01:05:42Z'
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
- [ ] #1 Adding a format shows no error on any row: a row's price and label are checked when first left, or on Save.
- [ ] #2 Removing a format shows no error on a row whose fields haven't been left.
- [ ] #3 Two rows alike are still refused when the second row's label is left, or on Save, and the refusal goes once the rows are told apart.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
