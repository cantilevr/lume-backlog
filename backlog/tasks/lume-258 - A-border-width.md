---
id: LUME-258
title: A border width
status: Done
assignee: []
created_date: '2026-12-15T15:41:41Z'
updated_date: '2026-12-15T15:47:00Z'
labels:
  - site
milestone: m-3
dependencies: []
type: feature
project: lume-tokens
ordinal: 180800
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

The site designs (lume-designs `src/site/Pages.tsx`) draw 1px borders: under the header, round a table and between its rows. lume-site's lint refuses any unit and any keyword width, and lume-tokens has no border width, so the site cannot draw them. The new token takes the value Tailwind gives its default border (1px), under Tailwind's own theme name if it has one, as LUME-256's tokens do, so Console and Cellar look the same with this version.

Built from lume-tokens `docs/README.md` (How it's built, The tokens, Versions: a `minor`), lume-designs `src/site/Pages.tsx`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 tokens.css and the TypeScript module carry a 1px border width
- [x] #2 Its value is the one Tailwind gives its default border, so Console and Cellar look the same with this version as before
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add `tokens/border-width.json` with one token, `border-width.default`: `1px`, `$type: dimension`, on the CSS variable `--default-border-width`. That is Tailwind v4's own theme name for it: Tailwind's bare `border`, `border-b`, `divide-x`/`divide-y` utilities read `--default-border-width` and fall back to `1px` (tailwindcss 4.3.5). So declaring it at 1px changes nothing in Console and Cellar.
- The TypeScript module gets it as `borderWidth.default`, with no change to the build: the existing formats already handle a new group.
- `docs/README.md`: add a row to the tokens table, add `borderWidth` to the module's exports, and say what the token is for.
- Verify by running `pnpm build` and reading `dist/tokens.css`, `dist/index.js` and `dist/index.d.ts`. Label the PR `minor`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Tailwind v4's default `theme.css` doesn't declare `--default-border-width`. The utilities read it with `1px` as their fallback, so it is still Tailwind's theme name for the default border.
- The token path, `border-width.default` (TS `borderWidth.default`), was agreed with the user.
- Tailwind reads `--default-border-width` from its `@theme` at build time, not from the `:root` variable in tokens.css. The docs say only that the token is the width Tailwind's plain `border`/`divide` take, not that Tailwind reads the variable.
- Review: the docs bullet was narrowed and the new prose rewrapped at 100 characters. The empty opening commit stays, since the PR is squash-merged.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-tokens/pull/6
<!-- SECTION:FINAL_SUMMARY:END -->
