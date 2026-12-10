---
id: LUME-141
title: 'Add a wine: the page'
status: In Progress
assignee: []
created_date: '2026-12-08T15:25:48Z'
updated_date: '2026-12-10T22:00:00Z'
labels:
  - cellar
  - console
milestone: m-1
dependencies:
  - LUME-140
  - LUME-134
type: feature
project: lume-console
ordinal: 116000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `docs/pages/add-wine.md`. Designs: `#add-wine`, `#add-wine-filled`, `#add-wine-one-language`, `#add-wine-too-many-grapes`, `#add-wine-saving`, `#add-wine-failed`, `#add-wine-leave`, and Wines' `#wines-read-only`.

Saving lands on Wines for now. That's a stopgap until the wine's page exists: LUME-146 makes it open the new wine's page, as add-wine.md says.

Docs to update: doc-4, the seller's flow: add a wine: the page.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner fills in the producer, name, region, grapes, vintage, alcohol and notes, saves a draft, and lands on Wines with it listed. `/wines/new` needs `cellar:wines:add`.
- [ ] #2 "Add a wine" shows in Wines' header, in its empty state and on the home's card, only with `cellar:wines:add`.
- [ ] #3 The API's refusals land on their fields. Alcohol is typed in percent, and leaving with changes asks first.
- [ ] #4 An end-to-end test adds a wine and finds it in Wines.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/add-wine.md`, `docs/patterns/forms.md`, `docs/patterns/access.md` and `docs/patterns/shell.md`. Designs: `#add-wine`, `#add-wine-filled`, `#add-wine-one-language`, `#add-wine-too-many-grapes`, `#add-wine-saving`, `#add-wine-failed`, `#add-wine-leave`, and Wines' `#wines-read-only`.

```mermaid
sequenceDiagram
  actor O as Owner
  participant W as Wines, or the home's card
  participant A as Add a wine
  participant F as useLumeForm, adding
  participant API as lume-api
  participant Q as Query cache
  O->>W: Add a wine, shown only with cellar:wines:add
  W->>A: /cellar/wines/new, its beforeLoad needs cellar:wines:add
  O->>A: producer, name, region, grapes, vintage, alcohol "13,5", notes
  O->>A: Save, on once something is typed
  A->>F: checked with AddWineBody's rules
  alt refused before sending
    F-->>A: under the field, focus on it
  end
  F->>API: POST /cellar/wines, the whole form, alcohol 135, offers []
  alt refused on a field (grapes[2], name.pt)
    API-->>A: under that field
  else no answer, or a 5xx
    API-->>A: FormAlert with the reference, what's typed stays
  end
  API-->>F: the wine
  F->>Q: the account's wine lists and counts marked stale
  F->>A: onAdded
  A->>W: Wines, replacing Add a wine in the history (stopgap until LUME-146)
  Note over O,A: Cancel, or any move away with something typed, asks "Discard your changes?"
```

- **`platform/forms`, a form that adds** (`adds: { onAdded }`): it sends the whole form, counts changes against its defaults (Save off until something is typed, as every form), asks before you leave (`LeaveGuard`), shows Cancel (a link the page gives `FormActions`) instead of Discard, and on success calls `onAdded(answer)`; the page navigates with `ignoreBlocker`.
- **`useLumeForm` with lists and objects**, which LUME-140 left to this task: text is trimmed inside them before it's checked, compared and sent; a translated text drops a blank language and is `null` once none is left; changes are compared by value; an API refusal on `grapes[2]` or `name.pt` lands on that field (`grapes.2`, `name.pt`).
- **The page**: the `/wines/new` route (`needs cellar:wines:add`, its tab title, its place), `AddWinePage` (`Page`, `PageHeader`, `WineForm`), `WineForm` in `components/` (producer, name, region, grapes, vintage, alcohol, notes; formats come with LUME-142), and `useAddWine` in `api/`, which marks the account's wine lists and counts stale.
  - Producer and region: `ComboboxField`; name and notes: `TranslatedField` with the account's languages; grapes: `TagsField`, max 10; vintage: `NumberField`, no decimals, "Enter a year from 1800 to next year." for text; alcohol: `NumberField`, one decimal, "%", "Up to one decimal, such as 13,5.".
- **"Add a wine"**, only with `cellar:wines:add`: Wines' header, Wines' "No wines yet", and the home's card with no wines (a new `action` slot in `ModuleCard`, as designed).
- **The top bar**: Cellar › Wines › Add a wine, Wines a link: a route's place gains a parent page; the sidebar keeps Wines marked on its pages below it.
- **Tests**: the page (what it sends, one refusal before sending and one from the API, the 5xx alert, Cancel asking first, axe); Wines and `CellarCard` with and without the permission; the route's No access; `platform/forms`' form that adds; the top bar; end to end, adding a wine through the form and finding it in Wines.
- **Docs**: `forms.md` (the form that adds, lists and objects), `add-wine.md` (vintage a `NumberField`, the stopgap), `shell.md` (the parent page), `features.md`, `testing.md` (end to end).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: Save is off on an empty Add a wine, as every form; the design draws it on.
- Agreed: the breadcrumb is Cellar › Wines › Add a wine, as designed; `shell.md` gains a parent page.
- Agreed: vintage is a `NumberField` with no decimals, not a `TextField`.
- Saving lands on Wines with no "Saved" for now; LUME-146 opens the wine's page, which shows it.
<!-- SECTION:NOTES:END -->
