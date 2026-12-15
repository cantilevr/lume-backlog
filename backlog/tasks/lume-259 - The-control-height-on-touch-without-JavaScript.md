---
id: LUME-259
title: The control height on touch, without JavaScript
status: To Do
assignee: []
created_date: '2026-12-15T18:13:22Z'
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
- [ ] #1 tokens.css sets `--control-height` to 44px under `@media (pointer: coarse)`, with no attribute on `<html>`, and still under `[data-pointer="touch"]`
- [ ] #2 With a mouse, and in Console, controls are as before: 36px with a mouse, 44px on touch
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
