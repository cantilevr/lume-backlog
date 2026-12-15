---
id: LUME-259
title: The control height on touch, without JavaScript
status: Done
assignee: []
created_date: '2026-12-15T18:13:22Z'
updated_date: '2026-12-15T18:19:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-216
type: feature
project: lume-tokens
ordinal: 174500
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

`--control-height` is 44px only under `[data-pointer="touch"]`, which Console sets on `<html>` from JavaScript. lume-cellar renders on the server and works without JavaScript, so its controls (from LUME-217's "Try again" on) need the touch height from CSS alone. `size.control-touch` also applies on `:root` under `@media (pointer: coarse)`, beside its existing selector, so Console keeps working unchanged. How the token names its media query in `$extensions["com.cantilevr.css"]` is settled in this task: `"media": true` already means `@custom-media` for the breakpoint.

Built from lume-tokens `docs/README.md` (How it's built: CSS names; Versions: a `minor`), lume-cellar `docs/patterns/layout.md` (controls are 44px on touch and 36px with a mouse).

Docs to update: lume-cellar `docs/patterns/layout.md`, the 44px on touch needs no JavaScript.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 tokens.css sets `--control-height` to 44px under `@media (pointer: coarse)`, with no attribute on `<html>`, and still under `[data-pointer="touch"]`
- [x] #2 With a mouse, and in Console, controls are as before: 36px with a mouse, 44px on touch
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `tokens/size.json`: `size.control-touch` gets `"query": "(pointer: coarse)"` in `$extensions["com.cantilevr.css"]`, beside its `selector`: the token is also set on `:root` under `@media (pointer: coarse)`.
- `build.ts`: the `lume/css` format reads `query` and, for each token that has one, writes `@media <query> { :root { <name>: <value>; } }` after the selector blocks, so it is set with no attribute on `<html>`. `[data-pointer="touch"]` is kept unchanged.
- `docs/README.md`: "CSS names" describes `query`; the tokens table and the note on `size.control` say 44px on touch needs no JavaScript.
- Check by building and reading `dist/tokens.css`; the TypeScript module is unchanged.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The key's name, `query`, was agreed with the user: `"media": true` keeps meaning the breakpoint's `@custom-media`.
- Console sets `data-pointer="touch"` from `matchMedia('(pointer: coarse)')` (lume-console `src/platform/document/watch-pointer.ts`), so the new rule agrees with the attribute in Console.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-tokens/pull/7
<!-- SECTION:FINAL_SUMMARY:END -->
