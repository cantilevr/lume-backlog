---
id: LUME-101
title: 'Read-only Details: one line under the logo'
status: Done
assignee: []
created_date: '2026-12-07T13:41:21Z'
updated_date: '2026-12-07T14:01:11Z'
labels:
  - console
milestone: m-0
dependencies: []
priority: high
type: bug
project: lume-console
ordinal: 84000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Without permission to change the details, the Details page draws two lines in a row under the logo: the form's separator, then the description list's own top border (`DescriptionList`'s `border-t pt-6`). The design has one.

Built from: lume-console docs/pages/details.md (Without permission to change); design #details-read-only

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

A gap in Foundation: Sign-in, with LUME-100, so it is in that milestone and lands with it again (doc-6, Urgent fixes).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Without permission to change the details, one line separates the logo from the name and WhatsApp, as designed; Home's description list keeps its top border
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
On the urgent-fix integration branch `fix/sign-out-and-details`, from `main` (doc-6, Urgent fixes), which LUME-100 shares.

- `DescriptionList` draws its top line only when asked, `hasDivider`; `AccountSummary` (Home) asks, as the design's Home has it. Read-only Details' `DetailsValues` doesn't, so the `Separator` under the logo is the one line, as `#details-read-only` has it.
- `DescriptionListSkeleton` keeps its line: only Home uses it.
- Test: `test/ui/description-list.test.tsx` checks the line is drawn only with `hasDivider` (computed top border, in browser mode).
- `docs/patterns/features.md`'s `DescriptionList` row says when it draws the line.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The Details test runs in jsdom, without the CSS, so the line is checked in `DescriptionList`'s browser-mode test: Details uses the list without `hasDivider`, Home with it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/17
<!-- SECTION:FINAL_SUMMARY:END -->
