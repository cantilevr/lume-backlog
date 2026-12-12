---
id: LUME-160
title: 'Add a wine: suggestions'
status: Done
assignee: []
created_date: '2026-12-08T15:26:35Z'
updated_date: '2026-12-12T18:51:00Z'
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
- [x] #1 Typing in producer, region or grapes offers the account's values, and the field still takes one that isn't suggested.
- [x] #2 The wine's own form shows the same suggestions. Without `cellar:wines:list` the fields offer none.
- [x] #3 An end-to-end test picks a suggested producer.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/add-wine.md` (suggestions in `ComboboxField` and `TagsField`) and the designs `#add-wine-suggestions` and `#add-wine-no-suggestions`.

- `ui/`: `Combobox`'s list behaviour (the `listbox` in a `Popover`, the first suggestion highlighted, the arrow keys, Enter or a click to pick, Escape and leaving to close) moves into `Suggestions`, which `Combobox` and `TagInput` share. `TagInput` anchors the list on its chips' box and gives a picked suggestion to `onAdd` as a tag.
- `platform/forms/`: `ComboboxField` renders `Combobox` and takes `suggestions` and `onTyped`. Picking a suggestion sets the field to it exactly, and anything typed is still taken as typed. `TagsField` takes the same props and adds a picked suggestion as a chip, following its existing rules (duplicates, `max`).
- `WineForm`: producer, region and grapes ask `useSuggestions` (`producer`, `region`, `grape`) for what's typed in them. Without `cellar:wines:list` they ask for nothing and offer no suggestions (agreed: the guard is kept). Add a wine and the wine's page both use `WineForm`, so they get the same suggestions.
- Tests: `TagInput` (browser), `ComboboxField` and `TagsField`, and `WineForm` on Add a wine and on the wine's page, with and without `cellar:wines:list`. The end-to-end test that adds a wine picks its producer from the suggestions of a wine added through the API.
- Docs: forms.md (the two fields' suggestions), features.md (`Suggestions`, `Combobox`, `TagInput`), wine.md (the suggestions call), testing.md (the end-to-end list).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The `cellar:wines:list` guard can be reached. Every Cellar route needs that permission, but after a stream reconnect every account query is refetched (live.md), and that doesn't run the route's check again. So the form can stay open after the permission goes. The test does the same: it refetches the account without the permission and then types.
- The fields tell `WineForm` what's typed only as it's typed, and nothing once it's left or a suggestion is picked. A wine's page opening with a producer therefore makes no call.
- In `TagsField`, Enter while the list is open adds the highlighted suggestion, as in `Combobox`. To add exactly what's typed, Escape first, or type a comma. A suggestion already listed is refused with the duplicate sentence, like a typed one.
- The producer, region and grapes inputs are now `combobox`es, so the tests that looked for them as `textbox`es look for `combobox`es.
- I couldn't run the end-to-end tests locally: the stack needs `PACKAGES_READ_TOKEN`. CI runs them.

- From review: no list opens and nothing can be picked while the field is read-only (saving) or `TagInput` is full. A list hidden that way stays shut afterwards, until the field is typed in again. `Suggestions` takes `isReadOnly`.
- From review: `Suggestions` has its own tests (`test/ui/suggestions.test.tsx`), moved from `combobox.test.tsx`.
- From review: the `WineForm` tests no longer depend on typing speed or a fixed sleep. The no-permission test uses fake timers and checks the query cache.
- From review: `TagsField` tells its owner what stays in its input after an add, which is a refused duplicate or nothing. forms.md now says so, rather than adding code in `TagInput` to tell a pick from Enter.
- Agreed with the user: grapes already on the wine aren't suggested (add-wine.md, forms.md).
- Agreed with the user: `noSuggestions` ("Nothing typed before") is dropped from add-wine.md's text, since the list just closes. The `#add-wine-no-suggestions` design in `lume-designs` is still out of date.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/55
<!-- SECTION:FINAL_SUMMARY:END -->
