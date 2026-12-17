---
id: LUME-261
title: The small breakpoint, and the breakpoints for Tailwind
status: Done
assignee: []
created_date: '2026-12-17T16:00:47Z'
updated_date: '2026-12-17T17:47:00Z'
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
- [x] #1 `tokens.css` sets `--breakpoint-sm: 640px` and declares `@custom-media --breakpoint-sm (min-width: 640px)`
- [x] #2 The TypeScript module exports `breakpoint.sm` as `"640px"`
- [x] #3 An app that adds `@plugin "@cantilevr/lume-tokens/tailwind"` gets `sm:`, `md:`, `max-sm:` and `max-md:` at lume-tokens' breakpoints, in a dev server as in a build, and a breakpoint added to lume-tokens reaches it with no change in the app
- [x] #4 The package depends on nothing from Tailwind
- [x] #5 lume-tokens' README lists the `sm` token, saying Console's components use it rather than the site designs, and how an app takes the plugin
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `tokens/breakpoint.json`: add `breakpoint.sm` at Tailwind's own value, with the same CSS extension as `md`: `--breakpoint-sm` on `:root`, and `"media": true` for its `@custom-media`. The TypeScript module exports it as `breakpoint.sm`.
- `build.ts`: a new `lume/tailwind` format writes `dist/tailwind.js` from the `breakpoint` group. It default-exports a plain Tailwind plugin object, `{ handler() {}, config: { theme: { extend: { screens } } } }`, so the package needs nothing from Tailwind.
- `package.json`: export `./tailwind` as `./dist/tailwind.js`. No Tailwind dependency of any kind.
- Every size token (breakpoints, spacing, type, the column, the radius, the control heights) moves from px to rem, at Tailwind's default values. The border width stays `1px`. This applies to the source and so to every output, the TypeScript module included.
- `docs/README.md`: list the `sm` token, noting that Console's components use it rather than the site designs; describe the plugin; show `@plugin` under "Using it"; give every size value in rem, with its px equivalent at a 16px root.
- Check: build, then in a scratch app using tailwindcss 4.3.5, compile under `@tailwindcss/vite` (dev server and build) and `@tailwindcss/postcss` (development).
- Release label `minor` (values changed on purpose, a token and an export added).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: this goes into `cellar/shared-catalogue` and not `chore/breakpoints-from-lume-tokens`, as the task names, so it ships with that milestone's deploy.
- Found in review: with `sm`/`md` in px and Tailwind's own `lg`/`xl`/`2xl` in rem, Tailwind 4.3.5 sorts breakpoints by unit when units differ. That put `max-md:`/`max-sm:` before `max-lg:`: at 700px wide, `max-lg:block max-md:hidden` stayed visible.
  - The user decided that every px token moves to rem ("they should've never used px in the first place"), except the 1px border width, and in the TypeScript module too, so it never disagrees with tokens.css. Every value now equals Tailwind's default theme literally: the breakpoints are `40rem` and `48rem`, and the plugin `extend`s `screens`, so `lg`/`xl`/`2xl` stay Tailwind's own and the order is right.
- The emails (lume-api `emails/src/Layout.tsx`) read `radius.base` and `size.controlTouch` (a button's `lineHeight`) from the module. They get rem once lume-api moves past 0.1.0, which classic Outlook on Windows may not read. The user accepted rem in the module; handling it is for lume-api.
- No `.d.ts` for `tailwind.js`: Tailwind loads it from CSS through `@plugin`, so nothing imports it from TypeScript.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-tokens/pull/8
<!-- SECTION:FINAL_SUMMARY:END -->
