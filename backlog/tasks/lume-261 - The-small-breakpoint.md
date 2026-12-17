---
id: LUME-261
title: The small breakpoint
status: To Do
assignee: []
created_date: '2026-12-17T16:00:47Z'
labels:
  - console
dependencies: []
type: chore
project: lume-tokens
ordinal: 214000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/console-layout-tokens

Console's `ui/` uses `sm:` (shadcn's alert dialog, the sidebar's rail, `repeated-rows`), and Console's docs say `ui/` takes every value from lume-tokens; but lume-tokens holds only `md`, the one breakpoint the site designs use, so `sm:` is Tailwind's own 640px. This adds `sm` with Tailwind's value, declared as `md` is, so Console can take both breakpoints from lume-tokens. It is a minor release (doc-6, lume-tokens labels).

Built from lume-tokens `docs/README.md` and `tokens/breakpoint.json`; lume-console `docs/patterns/features.md` (`ui/` takes every value from lume-tokens).

Docs to update: none; lume-tokens' README changes in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `tokens.css` sets `--breakpoint-sm: 640px` and declares `@custom-media --breakpoint-sm (min-width: 640px)`
- [ ] #2 The TypeScript module exports `breakpoint.sm` as `"640px"`
- [ ] #3 lume-tokens' README lists the token, and says Console's components use it, not the site designs
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
