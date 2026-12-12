---
id: LUME-159
title: 'Wines: the filters'
status: Done
assignee: []
created_date: '2026-12-08T15:26:32Z'
updated_date: '2026-12-12T17:24:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-156
  - LUME-158
type: feature
project: lume-console
ordinal: 134000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 6 of Cellar: Catalogue, Finding wines.

Built from `docs/pages/wines.md` (`WineFilters`, `Combobox`). Design: `#wines-no-match`.

It bumps the client to the version with LUME-158.

Docs to update: doc-4, the seller's flow: wines: the filters.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Picking a producer, region or grape narrows the list, sending the exact value picked. Clearing it widens the list again.
- [x] #2 Filters that match nothing show "No wines match", with a way to clear them.
- [x] #3 An end-to-end test filters by a producer.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/wines.md` (`WineFilters`, `Combobox`) and the design `#wines-no-match`.

- Move `@cantilevr/lume-api-client` to 4.4.0, which has the wines' `producer`, `region` and `grape` filters and `GET .../cellar/suggestions`.
- `ui/combobox.tsx`: `Combobox`, Radix `Popover` with Console's own input and listbox. The input is a `combobox`, and its suggestions show in a `listbox` under it with the first one highlighted. It can be typed in freely. Picking a suggestion gives that exact value. Enter, or leaving the field, goes to its owner. When there are no suggestions, no list shows. `ui/filter-bar.tsx`: `FilterBar` and its skeleton, the filters' row.
- `features/cellar/api/use-suggestions.ts`: `useSuggestions(accountId, field, typed)`, with add-wine.md's rules (after two characters, 250 ms after typing stops, up to 10).
- `useWines` / `loadWines` / the route take `WineFilterValues` (`status`, `producer`, `region`, `grape`) from the address. Blank values are dropped; the others are trimmed and sent as given.
- Changing a filter isn't a page change (agreed in review). The route's loader runs only on opening (`shouldReload` on `enter`, blocking when the list was marked stale). `useWines` is `useInfiniteQuery` with `keepPreviousData`, and the page shows the table's skeleton after the usual delay while a changed filter's list loads.
- `WineFilters`: the status `ToggleGroup`, then producer, region and grape as `Combobox`es (placeholder = the label), then a ghost "Clear filters" with an X while any filter is set. Picking or entering a value navigates with it in the search. Emptying a field and pressing Enter or leaving removes that filter.
- `WinesPage`: "No wines yet" only when no filter is set; otherwise "No wines match" with "Clear filters".
- Tests: `Combobox` and `FilterBar` (browser), `useSuggestions`, `useWines`' filters, `WineFilters`, the page, and an end-to-end test that filters by a producer.

Agreed with the user:
- While a changed filter's wines load, only the table shows its skeleton; the header and filters stay and keep the focus (asked in review; wines.md and data.md updated).
- When asking for suggestions fails, no list shows and the field takes what's typed (wines.md and add-wine.md).
- A typed value applies on Enter or on leaving the field, not as you type.
- A filter is cleared by emptying it (Enter or leaving). There is no X in each field.
- With no suggestions the list closes, as add-wine.md says. The design's "Nothing typed before" (`#add-wine-no-suggestions`) is out of date.
- `Combobox` is not built on shadcn's `Command` (cmdk). Its input always says `aria-expanded="true"` and points at a list that isn't there while closed. Instead it's a Radix `Popover` with Console's own input and listbox; features.md says so.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- While the list is open, Enter picks the highlighted suggestion rather than applying what's typed: the list opens with the first one highlighted, as the design draws it. With no list (fewer than two characters, no suggestions, or after Escape), Enter applies what's typed.
- A filter asks for suggestions only for what's been typed in it since its value was last applied, so a filter opened from the address, or one just picked, makes no call.
- Clicking a suggestion keeps the focus in the field (the option takes no focus on mouse down), so picking isn't also a "leave" applying the half-typed text first.
- Lint keeps feature components free of HTML elements and `className`, so the filters' row and the fields' 176px width (the design's `w-44`) live in `ui/FilterBar`.
- `grape` was in wines.md's text table but not in the locales; it's added.
- For LUME-160: add-wine.md's `noSuggestions` text no longer has a state that shows it, now that the list closes, and the `#add-wine-no-suggestions` design needs updating in `lume-designs`.

- From review: Enter never picks a suggestion that no longer starts with what's typed. While the next answer is coming, the list keeps only the suggestions that still match the text, ignoring case and accents.
- From review: two filter changes in quick succession both apply. Navigation merges what changed into the current search.
- From review: a filtered list that fails throws to `PageError`. `PageFailed`'s "Try again" now also resets React Query's error boundary, so the page's own query asks again (errors.md, and a test in page-error.test.tsx).
- From review: coming back to Wines within the router's cache time used to show the stale cached list before the new one. That was already so before this PR, and contradicted wines.md. The route now waits for a stale list on opening.
- Left out: marking the suggestions stale when a wine changes. No doc asks for it, and the 30 s staleTime covers it.
- Not in this PR: the popover's animations, like those of the other existing `ui/` components, lack the `motion-safe:` prefix that accessibility.md asks for. That's existing drift across `ui/`; it would be a separate draft.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/54
<!-- SECTION:FINAL_SUMMARY:END -->
