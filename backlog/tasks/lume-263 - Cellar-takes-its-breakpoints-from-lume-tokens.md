---
id: LUME-263
title: Cellar takes its breakpoints from lume-tokens
status: Done
assignee: []
created_date: '2026-12-15T14:28:19Z'
updated_date: '2026-12-17T18:05:00Z'
labels:
  - cellar
dependencies:
  - LUME-261
type: chore
project: lume-cellar
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/breakpoints-from-lume-tokens

lume-cellar's `ui/` takes every value from lume-tokens, by its `layout.md`, and it already depends on lume-tokens 0.4.0: its variables sit on `:root`, outside Tailwind's layers, under Tailwind's theme names, so spacing, text, weight, line height, letter spacing and the column already follow lume-tokens, and controls take 44px under `(pointer: coarse)`. The breakpoint doesn't: Tailwind writes `md:` from its theme when it compiles, and `@tailwindcss/postcss` resolves tokens.css's `@custom-media` only when `NODE_ENV` is `production`, never under `next dev` or in the tests (tried against tailwindcss 4.3.5). The images' `sizes` write `(min-width: 768px)` themselves (`src/ui/gallery.tsx`, `src/ui/product-card.tsx`). LUME-261 adds a Tailwind plugin of the breakpoints, `@cantilevr/lume-tokens/tailwind`, which lume-cellar takes through `@plugin`.

Not part of Cellar: Shared catalogue.

Built from lume-tokens `docs/README.md`; lume-cellar `docs/patterns/layout.md`, `docs/conventions.md`, `src/ui/index.css`, `postcss.config.mjs`.

Docs to update: none; lume-cellar's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 lume-cellar depends on the lume-tokens release LUME-261 makes
- [x] #2 `md:` styles switch at lume-tokens' `breakpoint.md`, under `next dev`, in the tests and in the build
- [x] #3 The images' `sizes` take their breakpoint from lume-tokens
- [x] #4 Changing a lume-tokens value for spacing, text, weight, line height, letter spacing or the column changes lume-cellar's styles to match
- [x] #5 With lume-tokens' current values, lume-cellar's pages look as they did before: the existing tests pass unchanged
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `package.json`: `@cantilevr/lume-tokens` 0.4.0 → 0.5.0, the release LUME-261 made (sizes in rem, `breakpoint.sm`, the Tailwind plugin).
- `src/ui/index.css`: `@plugin "@cantilevr/lume-tokens/tailwind";`, so `md:` (and `max-md:`) take `breakpoint.md` in `next dev`, the tests and the build alike.
- `src/ui/gallery.tsx`, `src/ui/product-card.tsx`: the images' `sizes` read `breakpoint.md` from the TypeScript module: `(min-width: 48rem) …`. The two page tests that check `sizes` read it from the module too (agreed with the user: rem as the token gives it, at the same width as 768px).
- Spacing, text, weight, line height, letter spacing and the column already follow lume-tokens (its variables on `:root`, outside Tailwind's layers); checked, not changed.
- `docs/patterns/layout.md`, `docs/conventions.md`: `ui/` takes the breakpoint from lume-tokens' plugin and the images' `sizes` from its module.
- Checks, no automated test for #2 and #4 (agreed with the user): compile `src/ui/index.css` with `@tailwindcss/postcss` under each `NODE_ENV`, with the plugin's `md` changed, and see `md:` follow it; and see the utilities read the tokens' variables.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: the task branches from and merges into `cellar/shared-catalogue`, not `chore/breakpoints-from-lume-tokens`, so it deploys with that milestone, as LUME-261 did.
- Agreed with the user: the images' `sizes` take `breakpoint.md` as lume-tokens gives it, `48rem`, so the two page tests that checked `(min-width: 768px)` now read the token; AC #5's "unchanged" yields there. A rem in a media query is the browser's initial font size, so the switch is at the same 768px.
- Agreed with the user: no automated test compiles the CSS for #2 and #4; the checks below verify them.
- lume-cellar's page column is Tailwind's own `max-w-6xl`, decided in LUME-235 (tokens hold only the site's 768px column), so no lume-cellar class reads `--container-3xl`: for Cellar, "the column" in AC #4 has nothing to follow. Left as it is; changing it would change the pages (AC #5).
- The plugin `extend`s `screens`, so `sm`, `lg`, `xl` and `2xl` stay Tailwind's own; lume-cellar's `ui/` uses only `md:`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/26
<!-- SECTION:FINAL_SUMMARY:END -->
