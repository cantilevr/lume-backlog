---
id: LUME-262
title: Console takes spacing, type, the column and the breakpoints from lume-tokens
status: Done
assignee: []
created_date: '2026-12-15T14:28:19Z'
updated_date: '2026-12-17T18:12:00Z'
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
- [x] #1 Console depends on the lume-tokens release LUME-261 makes
- [x] #2 `sm:` and `md:` styles, and the sidebar's mobile form, switch at lume-tokens' `breakpoint.sm` and `breakpoint.md`, in the dev server, the tests and the build
- [x] #3 Changing a lume-tokens value for spacing, text, weight, line height, letter spacing or the column changes Console's styles to match
- [x] #4 With lume-tokens' current values, Console's pages look as they did before, controls at 36px with a mouse and 44px on touch included: the existing tests pass unchanged
- [x] #5 Console's docs say its breakpoints come from lume-tokens
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Bump `@cantilevr/lume-tokens` from 0.1.0 to 0.5.0, the release LUME-261 made. Its `tokens.css`, already imported in `src/ui/index.css`, sets spacing, type, the column and the border width on `:root` outside Tailwind's layers, so they follow lume-tokens with no other change.
- Add `@plugin "@cantilevr/lume-tokens/tailwind";` to `src/ui/index.css`, after `@import "tailwindcss";`, so `sm:`, `md:` and `max-*:` come from lume-tokens' `breakpoint` tokens in the dev server, Vitest and the build alike.
- `src/ui/use-mobile.ts` drops its own 768 and reads `breakpoint.md` from `@cantilevr/lume-tokens`' module, matching `(min-width: <breakpoint.md>)` as Tailwind's `md:` does.
- Tests: in each component's own `ui/` test, `sm:` and `md:` styles and the sidebar's sheet switch at `breakpoint.sm` and `breakpoint.md`, read from lume-tokens' module, through a shared helper, `test/ui/breakpoints.ts`. The existing tests stay as they are (AC #4).
- Since lume-tokens' current values equal Tailwind's defaults, no test can tell Console follows them; that, and the build's breakpoints, are checked by hand by changing the values in the installed package, and described here.
- Docs: `docs/conventions.md` (Tokens row) and `docs/patterns/features.md` (`ui/`) say the breakpoints come from lume-tokens, through its Tailwind plugin; `docs/patterns/shell.md` names the sidebar's breakpoint as lume-tokens' `breakpoint.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `useIsMobile` matches `(width < <breakpoint.md>)`, the query Tailwind writes for `max-md:`, and reads `mql.matches` instead of comparing `innerWidth` to a number, so it and `md:` switch at exactly the same width.
- The breakpoint cases take their widths from lume-tokens' module (`test/ui/breakpoints.ts`, named in `docs/patterns/testing.md`), so it passes whatever the values are. Run without the `@plugin` line and with changed values, the `sm:` and `md:` cases fail, so they catch a missing plugin.
- Review: the cases first sat in one file of their own; they moved to their owners' files (`repeated-rows`, `field-columns`, `sidebar`), per testing.md. The existing 1024/375 `FieldColumns` test is left unedited (AC #4), though the new one at `breakpoint.md` covers it; deleting it after merge is an optional tidy-up.
- The dev server's CSS still has Tailwind's own `lg`/`xl`/`2xl` screens. Console's code uses none of them; they come from shadcn's and Tailwind's own CSS.
- Hand check (AC #2 and #3). In the installed package I set `breakpoint.sm` to 30rem and `breakpoint.md` to 60rem (in `tailwind.js`, `index.js` and `tokens.css`), `--spacing` to 0.5rem, `--text-sm` to 1.5rem, `--font-weight-semibold` to 800, `--leading-relaxed` to 2, `--tracking-tight` to -0.1em and `--container-3xl` to 30rem. Then:
  - Tests: the breakpoint test passed at 479/480px and 959/960px.
  - Computed styles: an element with `p-4 text-sm font-semibold leading-relaxed tracking-tight max-w-3xl` came out at 32px padding, 24px text, weight 800, 48px line height, −2.4px letter spacing and 480px max width.
  - Dev server: `index.css` held `width >= 30rem` and `width >= 60rem`, and no 40/48rem.
  - `vite build`: the CSS held `width>=30rem` and `width>=60rem`, and no 40/48rem; the bundle's `useIsMobile` read 60rem.
  - After restoring the package, Vite's dependency cache had to be cleared before the tests saw 40/48rem again.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/72
<!-- SECTION:FINAL_SUMMARY:END -->
