---
id: LUME-159
title: 'Wines: the filters'
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:32Z'
updated_date: '2026-12-12T16:51:00Z'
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
- [ ] #1 Picking a producer, region or grape narrows the list, sending the exact value picked. Clearing it widens the list again.
- [ ] #2 Filters that match nothing show "No wines match", with a way to clear them.
- [ ] #3 An end-to-end test filters by a producer.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/wines.md` (`WineFilters`, `Combobox`) and the design `#wines-no-match`.

- Move `@cantilevr/lume-api-client` to 4.4.0, which has the wines' `producer`, `region` and `grape` filters and `GET .../cellar/suggestions`.
- `ui/combobox.tsx`: `Combobox` from shadcn's `Popover` and `Command` (adds `cmdk`). A text input whose suggestions show in a list under it, the first one highlighted. It can be typed in freely. Picking a suggestion gives that exact value. Enter, or leaving the field, gives what's typed. When there are no suggestions the list closes and what's typed stays.
- `features/cellar/api/use-suggestions.ts`: `useSuggestions(accountId, field, prefix)`, with add-wine.md's rules (after two characters, 250 ms after typing stops, up to 10). `reloadWineLists` also marks the suggestions stale, so a value saved on a wine is suggested straight away.
- `useWines` / `loadWines` / the route take a `WineFilters` value (`status`, `producer`, `region`, `grape`) from the address. Blank text values are dropped, and each one is sent exactly as given.
- `WineFilters`: the status `ToggleGroup`, then producer, region and grape as `Combobox`es (placeholder = the label), then a ghost "Clear filters" with an X while any filter is set. Picking or entering a value navigates with it in the search. Emptying a field and pressing Enter or leaving removes that filter.
- `WinesPage`: "No wines yet" only when no filter is set; otherwise "No wines match" with "Clear filters".
- Tests: component tests for `Combobox` (pick, free text on Enter or leaving, no suggestions closes the list) and `WineFilters`/`WinesPage` (the exact value sent, clearing one widens, no match with clear). An end-to-end test filters by a producer.

Agreed with the user:
- A typed value applies on Enter or on leaving the field, not as you type.
- A filter is cleared by emptying it (Enter or leaving). There is no X in each field.
- With no suggestions the list closes, as add-wine.md says. The design's "Nothing typed before" is out of date.
<!-- SECTION:PLAN:END -->
