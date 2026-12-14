---
id: LUME-205
title: 'Languages: the wines a removal sends back to drafts'
status: To Do
assignee: []
created_date: '2026-12-14T19:54:02Z'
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
- [ ] #1 Removing English, with Cellar on and `cellar:wines:list`, shows Save's spinner while it counts, then "3 published wines are named only in English and go back to drafts." in the dialog; with none, the dialog has no such sentence.
- [ ] #2 If the count can't load, the dialog says "Published wines named only in English go back to drafts." Without Cellar, or without `cellar:wines:list`, nothing is counted and the dialog has no sentence about wines.
- [ ] #3 An end-to-end test publishes a wine named only in English, removes English, sees the count in the dialog, and then sees the wine a draft in Wines.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
