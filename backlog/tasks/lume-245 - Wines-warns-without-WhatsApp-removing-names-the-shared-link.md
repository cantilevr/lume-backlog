---
id: LUME-245
title: Wines warns without WhatsApp; removing names the shared link
status: Done
assignee: []
created_date: '2026-12-15T00:45:07Z'
updated_date: '2026-12-16T13:52:00Z'
labels:
  - cellar
  - console
milestone: m-3
dependencies:
  - LUME-244
type: feature
project: lume-console
ordinal: 203000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5 of Cellar: Shared catalogue, Console points to the shared link.

Built from lume-console `pages/wines.md` (`noWhatsappContact`, the remove dialogs). Designs: `#wines-no-whatsapp`.

`removeWineBodyEarly` and `removeSheetBodyEarly` go.

This task closes the slice. Check, in production: Wines' link opens the catalogue.

Docs to update: doc-4, "Where it's used": Console's shared link.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Without WhatsApp, Wines shows `noWhatsappContact` above the table, with "Add WhatsApp" for whoever may change the details
- [x] #2 Removing a wine, or its sheet, says it leaves the shared link
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `pages/wines.md` (the WhatsApp notice, `noWhatsappContact`), `pages/wine.md` (the remove dialogs' text) and `patterns/features.md` (`NoticeAlert`); design `#wines-no-whatsapp`.

- `ui/NoticeAlert`: besides the button it has (`action`, `onAction`, `isPending`), it takes a link instead: the app's `Link`, drawn as the same small outline button through `asChild` (agreed). `FormAlert` keeps the button.
- Wines: reads the account's `whatsapp` from `account`'s `useAccount`; without one, a `NoticeAlert` with `noWhatsappContact`, and "Add WhatsApp" linking to `settings/details` only with `account:details:change`. So `NoticeAlert`'s action becomes optional too.
- Keys: `noWhatsappContact` in `cellar`'s locales; `removeWineBody` and `removeSheetBody` replace `removeWineBodyEarly` and `removeSheetBodyEarly`, which go.
- Tests: `NoticeAlert` with a link, and with no action; Wines: the notice with "Add WhatsApp" to Details, without the link for someone without `account:details:change`, and no notice with a WhatsApp; the wine page's and `SheetField`'s remove dialogs' new text.
- Docs: `wines.md`, `wine.md` (the early keys go, the milestone notes), `features.md` (`NoticeAlert`'s row).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: `NoticeAlert` takes a link node (drawn as its outline button through `asChild`), not a button that navigates, so "Add WhatsApp" is a real link.
- The notice sits under the header, above the filters, as the design `#wines-no-whatsapp` draws it; `wines.md` said "above the table" and now says where exactly. It also shows in "No wines yet", as the design has it outside the filters.
- Review: no blocking findings. One wording nit in `wine.md`'s Milestones, fixed. `LinkRow`'s notice also draws a link as an outline button; left as is, as each part names its own action.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/71
<!-- SECTION:FINAL_SUMMARY:END -->
