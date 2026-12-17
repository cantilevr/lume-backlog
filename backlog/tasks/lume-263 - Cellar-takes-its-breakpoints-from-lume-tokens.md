---
id: LUME-263
title: Cellar takes its breakpoints from lume-tokens
status: To Do
assignee: []
created_date: '2026-12-15T14:28:19Z'
updated_date: '2026-12-17T16:12:11Z'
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
- [ ] #1 lume-cellar depends on the lume-tokens release LUME-261 makes
- [ ] #2 `md:` styles switch at lume-tokens' `breakpoint.md`, under `next dev`, in the tests and in the build
- [ ] #3 The images' `sizes` take their breakpoint from lume-tokens
- [ ] #4 Changing a lume-tokens value for spacing, text, weight, line height, letter spacing or the column changes lume-cellar's styles to match
- [ ] #5 With lume-tokens' current values, lume-cellar's pages look as they did before: the existing tests pass unchanged
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
