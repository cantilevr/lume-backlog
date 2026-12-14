---
id: LUME-205
title: 'Languages: the wines a removal sends back to drafts'
status: Done
assignee: []
created_date: '2026-12-14T19:54:02Z'
updated_date: '2026-12-14T22:27:00Z'
labels:
  - cellar
  - console
milestone: m-2
dependencies:
  - LUME-203
  - LUME-204
type: feature
project: lume-console
ordinal: 164000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2 of Cellar: Languages, The count before removing.

Built from `docs/pages/languages.md` (the wines' sentence), `patterns/features.md` (`modules.ts`' `namedOnlyIn`). Designs: `#languages-counting`, `#languages-drafted`.

It rewrites `languages.md`'s Calls row for LUME-204's endpoint, and adds what doesn't exist yet: `cellar`'s `countNamedOnlyIn`, a function on `queryClient.fetchQuery` with `staleTime: 0`, so each Save counts afresh, and the `namedOnlyIn` part of `HomeModule` in `app/modules.ts`, passed to the Languages route. Its shape keeps `account` from knowing `cellar`'s texts: `namedOnlyIn: { count( queryClient, accountId, language): Promise<number>; Sentence: ComponentType<{ count: number | null; language: Language }> }`, `cellar`'s; the dialog awaits each module's `count` on Save (a failure is `null`) and draws each module's `Sentence`, which shows `wineDrafted_*` for a count above 0, `winesDraftedUncounted` for `null`, and nothing for 0. A module the person lacks, or the account has off, isn't asked. Bumps the client to the version with LUME-204. Its end-to-end test adds `publishWine` to `e2e/support` (LUME-202's `changeLanguages` is there), and waits for the listener: the wine turns draft after Save answers.

This task closes the slice and the milestone. Check, in production: with a published wine named only in English, removing English says "1 published wine is named only in English and goes back to drafts." before Save.

Docs: lume-console `pages/languages.md` (the Calls row), `patterns/features.md` (`namedOnlyIn`'s shape).

Docs to update: doc-8, the new section: the count before removing.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Removing English, with Cellar on and `cellar:wines:list`, shows Save's spinner while it counts, then "3 published wines are named only in English and go back to drafts." in the dialog; with none, the dialog has no such sentence.
- [x] #2 If the count can't load, the dialog says "Published wines named only in English go back to drafts." Without Cellar, or without `cellar:wines:list`, nothing is counted and the dialog has no sentence about wines.
- [x] #3 An end-to-end test publishes a wine named only in English, removes English, sees the count in the dialog, and then sees the wine a draft in Wines.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/languages.md` (the wines' sentence, its Calls row), `patterns/features.md` (`modules.ts`' `namedOnlyIn`), `patterns/forms.md`, `patterns/data.md`, and the designs `#languages-counting` and `#languages-drafted`.

- **Client.** Bump `@cantilevr/lume-api-client` to 4.9.0, the first with LUME-204's `countNamedOnlyIn` (4.8.0 doesn't have it).
- **`cellar`.** `api/count-named-only-in.ts`: `countNamedOnlyIn(queryClient, accountId, language): Promise<number>`, `queryClient.fetchQuery` on Orval's `getCountNamedOnlyInQueryOptions` with `staleTime: 0`, so each Save counts afresh; answers `total`. `components/wines-drafted.tsx`: `WinesDrafted({ count, language })`, the `Sentence`: `wineDrafted_*` above 0, `winesDraftedUncounted` for `null`, nothing for 0, in a `ConfirmDialogLine`. Its texts in `cellar`'s locales. Both exported from `index.ts`.
- **`account`.** `HomeModule` gains an optional `namedOnlyIn: { count(queryClient, accountId, language): Promise<number>; Sentence: ComponentType<{ count: number | null; language: Language }> }`. `LanguagesPage` takes `modules`; on Save with a language unticked, the form is held as saving (Save's spinner, boxes and Discard disabled) while it awaits each `count` of the modules you have (`hasModule`, so Cellar on and `cellar:wines:list`) that have `namedOnlyIn`, a failure becoming `null`; then the dialog opens, drawing each module's `Sentence` under its body.
- **`app`.** `modules.ts` adds cellar's `namedOnlyIn`; the Languages route passes `modules` to the page.
- **`platform/forms`.** `useLumeForm` gains `form.hold(work)`: the page's own work before saving counts as saving, so the form is held while it runs (agreed: counting locks the form like saving).
- **`ui/`.** `ConfirmDialog` takes `children`, drawn after its description in the one described region; new `ConfirmDialogLine`, a paragraph in the description's style (agreed).
- **Docs.** `pages/languages.md` (the Calls row: `GET /accounts/{accountId}/cellar/named-only-in?language=en`, `cellar`'s `countNamedOnlyIn`; the counting held as saving), `patterns/features.md` (`namedOnlyIn`'s shape, optional; `ConfirmDialog`'s children and `ConfirmDialogLine`), `patterns/forms.md` (`form.hold`).
- **Tests.** Page tests: removing English with Cellar on shows the count's sentence (3, 1), none with 0, the uncounted sentence on a failure, no call and no sentence without Cellar or without `cellar:wines:list`, the form held while counting. `countNamedOnlyIn` asks afresh each time. `WinesDrafted` in both languages. E2E: `publishWine` in `e2e/support/wines.ts`; publish a wine named only in English, remove English, see the count in the dialog, then the wine a draft in Wines once the listener has run.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Counting holds the form as saving (fields and Discard disabled), a departure from `#languages-counting`, where only Save is busy: agreed, so nothing can change between Save and the dialog.
- `namedOnlyIn` is optional on `HomeModule`: agreed.
- The sentence is carried by `ConfirmDialog`'s `children` and a new `ConfirmDialogLine`: agreed.
- `countNamedOnlyIn` uses `queryClient.query`, not the `fetchQuery` the task names: lint refuses `fetchQuery` as deprecated, and `query` with `staleTime: 0` does the same (it throws on failure, and fetches afresh each time), as `loadWineCounts` already does.
- `ConfirmDialog`'s description is now a `div` holding the body's paragraph and its lines, so the one `aria-describedby` covers them all; two `AlertDialogDescription`s, as the design draws, would share one id.
- The end-to-end test needs a fresh `pnpm build` locally, since `pnpm preview` serves the last build.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/63
<!-- SECTION:FINAL_SUMMARY:END -->
