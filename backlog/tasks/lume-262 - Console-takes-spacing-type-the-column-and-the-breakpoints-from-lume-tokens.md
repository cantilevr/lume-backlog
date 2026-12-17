---
id: LUME-262
title: Console takes spacing, type, the column and the breakpoints from lume-tokens
status: To Do
assignee: []
created_date: '2026-12-15T14:28:19Z'
updated_date: '2026-12-17T16:12:11Z'
labels:
  - console
dependencies:
  - LUME-256
  - LUME-259
  - LUME-261
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/breakpoints-from-lume-tokens

Console depends on lume-tokens 0.1.0, though Console's docs say `ui/` takes every value from lume-tokens. Spacing, text, weight, line height, letter spacing, the column and the `md` breakpoint arrived in 0.2.0 (LUME-256), the border width in 0.3.0 (LUME-258), the touch control height under `@media (pointer: coarse)` in 0.4.0 (LUME-259), and LUME-261 adds the `sm` breakpoint and a Tailwind plugin of the breakpoints, `@cantilevr/lume-tokens/tailwind`. Meanwhile `sm:` and `md:` are Tailwind's own, and `src/ui/use-mobile.ts` (shadcn's sidebar hook) writes 768 itself. Console takes the release LUME-261 makes.

What the newer release already gives, and what it doesn't:
- `tokens.css` sets its variables on `:root`, outside Tailwind's layers, under Tailwind's theme names, so they win over Tailwind's `@layer theme`: spacing, text, weight, line height, letter spacing, the column and the border width follow lume-tokens once Console takes the release.
- The touch height changes nothing on screen: Console already sets `data-pointer` from `(pointer: coarse)` and `--control-height` reads it; the media query gives the same 44px.
- The breakpoints don't follow: Tailwind writes `sm:` and `md:` from its theme when it compiles, and `@tailwindcss/vite` resolves tokens.css's `@custom-media` only in `vite build`, never in the dev server or Vitest's browser mode (tried against tailwindcss 4.3.5). LUME-261's plugin sets them, through `@plugin`.

Not part of Cellar: Shared catalogue.

Built from lume-tokens `docs/README.md`; lume-console `docs/conventions.md`, `docs/patterns/features.md` (`ui/`, `data-pointer`), `docs/patterns/testing.md`, `src/ui/index.css`, `src/ui/use-mobile.ts`.

Docs to update: none; Console's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Console depends on the lume-tokens release LUME-261 makes
- [ ] #2 `sm:` and `md:` styles, and the sidebar's mobile form, switch at lume-tokens' `breakpoint.sm` and `breakpoint.md`, in the dev server, the tests and the build
- [ ] #3 Changing a lume-tokens value for spacing, text, weight, line height, letter spacing or the column changes Console's styles to match
- [ ] #4 With lume-tokens' current values, Console's pages look as they did before, controls at 36px with a mouse and 44px on touch included: the existing tests pass unchanged
- [ ] #5 Console's docs say its breakpoints come from lume-tokens
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
