---
id: LUME-257
title: The site takes spacing, type, the column and the breakpoint
status: In Progress
assignee: []
created_date: '2026-12-15T14:28:02Z'
updated_date: '2026-12-15T15:27:00Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-256
  - LUME-220
type: chore
project: lume-site
ordinal: 180600
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

lume-site upgrades to the lume-tokens version LUME-256 releases, compiles its `@custom-media` with `postcss-custom-media`, since browsers don't read it yet, and its Stylelint allows `@media (--breakpoint-md)` while still refusing any other unit. lume-site's own docs change with it: `patterns/layout.md`, the text's width is the column token (768px) rather than "72 characters"; `conventions.md`, the breakpoint and `postcss-custom-media`.

Built from lume-site `docs/conventions.md` (Rules lint enforces), `patterns/layout.md`; lume-tokens `docs/README.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A component that takes its spacing, text size, weight, line height, letter spacing and width from lume-tokens passes lint
- [ ] #2 A style under @media (--breakpoint-md) applies at 768px and wider in the built site, and not below
- [ ] #3 A media query with a literal width, such as @media (min-width: 40em), fails lint
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Upgrade `@cantilevr/lume-tokens` to 0.2.0, which LUME-256 released: spacing, text, weight, leading, tracking, `--container-3xl` and `@custom-media --breakpoint-md`.
- Add `postcss-custom-media` in `postcss.config.js`, which Vite runs on `src/styles/` and on every `.astro` `<style>`. Its `importFrom` points at the tokens' `tokens.css`, so a component's `@media (--breakpoint-md)` compiles to `(min-width: 768px)` even when the component doesn't import the tokens itself.
- Stylelint: `unit-allowed-list` stays empty. A media query naming a custom media query passes, and a literal width such as `(min-width: 40em)` fails, because `em` is a unit. Any other rule that refuses the custom media query gets adjusted.
- The real use, as agreed: the layout's `<main>` gets the design's column (`Pages.tsx`), in `Page.astro`'s scoped `<style>`, with no class. That is `max-width: var(--container-3xl)`, centred, as a flex column with `gap` of `--spacing-5` and padding of `--spacing-6` / `--spacing-4` on phones. From `@media (--breakpoint-md)` it is `--spacing-10` / `--spacing-8` with `gap` of `--spacing-6`. The body gets `margin: 0`, since the design has no browser margin.
- Tests: a Playwright test checks `<main>`'s padding at 767px and 768px wide (AC #2). AC #1 is the column itself passing lint. For AC #3 the PR describes a check: adding `@media (min-width: 40em)` makes `pnpm lint` fail.
- Docs: `patterns/layout.md` says the text's width is the column token (768px), not "72 characters". `conventions.md` gets the breakpoint and `postcss-custom-media`. `patterns/testing.md` gets the breakpoint test.
<!-- SECTION:PLAN:END -->
