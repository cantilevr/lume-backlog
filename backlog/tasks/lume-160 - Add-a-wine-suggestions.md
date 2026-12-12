---
id: LUME-160
title: 'Add a wine: suggestions'
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:35Z'
updated_date: '2026-12-12T17:30:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-159
  - LUME-158
type: feature
project: lume-console
ordinal: 135000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Catalogue, Finding wines.

Built from `docs/pages/add-wine.md` (suggestions in `ComboboxField` and `TagsField`). Designs: `#add-wine-suggestions`, `#add-wine-no-suggestions`.

This task closes the slice. Check, in production: filter Wines by a producer picked from its suggestions.

Docs to update: doc-4, the seller's flow: add a wine: suggestions.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Typing in producer, region or grapes offers the account's values, and the field still takes one that isn't suggested.
- [ ] #2 The wine's own form shows the same suggestions. Without `cellar:wines:list` the fields offer none.
- [ ] #3 An end-to-end test picks a suggested producer.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/add-wine.md` (suggestions in `ComboboxField` and `TagsField`) and the designs `#add-wine-suggestions` and `#add-wine-no-suggestions`.

- `ui/`: `Combobox`'s list behaviour (the `listbox` in a `Popover`, the first suggestion highlighted, the arrow keys, Enter or a click to pick, Escape and leaving to close) moves into a part that `Combobox` and `TagInput` share. `TagInput` anchors the list on its chips' box and gives a picked suggestion to `onAdd` as a tag.
- `platform/forms/`: `ComboboxField` renders `Combobox` and takes `suggestions` and `onTyped`. Picking a suggestion sets the field to it exactly, and anything typed is still taken as typed. `TagsField` takes the same props and adds a picked suggestion as a chip, following its existing rules (duplicates, `max`).
- `WineForm`: producer, region and grapes ask `useSuggestions` (`producer`, `region`, `grape`) for what's typed in them. Without `cellar:wines:list` they ask for nothing and offer no suggestions (agreed: the guard is kept, although the Cellar route already needs that permission). Add a wine and the wine's page both use `WineForm`, so they get the same suggestions.
- Tests: `Combobox`/`TagInput` (browser), `ComboboxField` and `TagsField`, `WineForm` on Add a wine and on the wine's page, with and without `cellar:wines:list`. The end-to-end test that adds a wine picks its producer from the suggestions of a wine added through the API.
- Docs: forms.md (the two fields' suggestions), features.md if the shared part needs a row, testing.md (the end-to-end list).
<!-- SECTION:PLAN:END -->
