---
id: LUME-261
title: The small breakpoint, and the breakpoints for Tailwind
status: In Progress
assignee: []
created_date: '2026-12-17T16:00:47Z'
updated_date: '2026-12-17T17:34:00Z'
labels:
  - console
  - cellar
dependencies: []
type: chore
project: lume-tokens
ordinal: 214000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/breakpoints-from-lume-tokens

Console's and lume-cellar's `ui/` take every value from lume-tokens, by their docs, but their breakpoints are Tailwind's own. Tailwind writes `sm:` and `md:` from its theme when it compiles, and reads neither a CSS variable nor tokens.css's `@custom-media` there: `@tailwindcss/vite` and `@tailwindcss/postcss` run Lightning CSS, which resolves `@custom-media`, only in a production build, so the dev server and the tests would never apply a variant built on it (tried against tailwindcss 4.3.5). A Tailwind plugin that sets `screens` does work everywhere and keeps `max-*:`, and it can be a plain object, `{ handler() {}, config: { theme: { extend: { screens } } } }`, so lume-tokens needs no dependency on Tailwind to ship it. lume-tokens builds it from the breakpoint tokens, so both apps take it with `@plugin` and a breakpoint added here reaches both.

lume-tokens holds only `md`, the one breakpoint the site designs use; Console's `ui/` also uses `sm:` (shadcn's alert dialog, the sidebar's rail, `repeated-rows`), so this adds `sm` with Tailwind's value, declared as `md` is. It is a minor release (doc-6, lume-tokens labels).

Built from lume-tokens `docs/README.md`, `tokens/breakpoint.json` and `build.ts`; lume-console `docs/patterns/features.md` (`ui/` takes every value from lume-tokens); lume-cellar `docs/patterns/layout.md`.

Docs to update: none; lume-tokens' README changes in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `tokens.css` sets `--breakpoint-sm: 640px` and declares `@custom-media --breakpoint-sm (min-width: 640px)`
- [ ] #2 The TypeScript module exports `breakpoint.sm` as `"640px"`
- [ ] #3 An app that adds `@plugin "@cantilevr/lume-tokens/tailwind"` gets `sm:`, `md:`, `max-sm:` and `max-md:` at lume-tokens' breakpoints, in a dev server as in a build, and a breakpoint added to lume-tokens reaches it with no change in the app
- [ ] #4 The package depends on nothing from Tailwind
- [ ] #5 lume-tokens' README lists the `sm` token, saying Console's components use it rather than the site designs, and how an app takes the plugin
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `tokens/breakpoint.json`: add `breakpoint.sm`, `640px` (Tailwind's own value), with the same CSS extension as `md`: `--breakpoint-sm` on `:root`, and `"media": true` for `@custom-media --breakpoint-sm (min-width: 640px)`. The TypeScript module exports it as `breakpoint.sm` without any other change.
- `build.ts`: a new `lume/tailwind` format writes `dist/tailwind.js` from the `breakpoint` group. It default-exports a plain Tailwind plugin object, `{ handler() {}, config: { theme: { extend: { screens: { sm: "640px", md: "768px" } } } } }`, so the package needs nothing from Tailwind.
- `package.json`: export `./tailwind` as `./dist/tailwind.js`. No Tailwind dependency of any kind.
- `docs/README.md`: list the `sm` token, noting that Console's components use it and the site designs don't; describe the plugin output; add the `@plugin "@cantilevr/lume-tokens/tailwind";` row under "Using it".
- Check: build, then in a scratch app using tailwindcss 4.3.5 and `@plugin` on the built package, confirm that `sm:`, `md:`, `max-sm:` and `max-md:` compile at 640px/768px under `@tailwindcss/vite` both in the dev server and in `vite build`, and under `@tailwindcss/postcss` in development. Then confirm that a breakpoint added to the tokens comes through after a rebuild, with no change in the app.
- Release label `minor`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: this goes into `cellar/shared-catalogue` and not `chore/breakpoints-from-lume-tokens`, as the task names, so it ships with that milestone's deploy.
<!-- SECTION:NOTES:END -->
