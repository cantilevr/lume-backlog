---
id: LUME-257
title: The site takes spacing, type, the column and the breakpoint
status: Done
assignee: []
created_date: '2026-12-15T14:28:02Z'
updated_date: '2026-12-15T15:33:00Z'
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
- [x] #1 A component that takes its spacing, text size, weight, line height, letter spacing and width from lume-tokens passes lint
- [x] #2 A style under @media (--breakpoint-md) applies at 768px and wider in the built site, and not below
- [x] #3 A media query with a literal width, such as @media (min-width: 40em), fails lint
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Upgrade `@cantilevr/lume-tokens` to 0.2.0, which LUME-256 released.
- Add `postcss-custom-media` in `postcss.config.js`, with `@csstools/postcss-global-data` feeding it the tokens' `tokens.css`. That way `@media (--breakpoint-md)` compiles to its width in `src/styles/` and in every `.astro` `<style>`, without each one importing the tokens.
- Stylelint: `unit-allowed-list` stays empty, so a literal width such as `(min-width: 40em)` still fails.
- The real use, as agreed: the layout's `<main>` gets the design's column (lume-designs `src/site/Pages.tsx`), in `Page.astro`'s scoped `<style>`, with no class. Phones get padding `--spacing-6` / `--spacing-4` and gap `--spacing-5`. From the breakpoint it is `--spacing-10` / `--spacing-8` with gap `--spacing-6`, at most `--container-3xl`. The body gets `margin: 0`.
- Tests: Playwright checks the column's padding at 767px and 768px.
- Docs: `patterns/layout.md` (the column replaces "72 characters"), `conventions.md` (the breakpoint, the PostCSS plugins, the media query rule), `patterns/testing.md`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `postcss-custom-media` resolves each file on its own, and every Astro `<style>` is a separate file, so it needs `@csstools/postcss-global-data` to know the tokens' `@custom-media`. Nothing from `tokens.css` is copied into the output.
- Two Stylelint rules beyond what the task names:
  - `no-unknown-custom-media`, with `tokens.css` as a `referenceFiles` entry, so a name such as `(--breakpoint-lg)` fails instead of the browser silently ignoring it.
  - `at-rule-disallowed-list: custom-media`, so the breakpoint comes only from the tokens, as custom properties already do.
- `box-sizing: border-box` on `<main>` and `margin: 0` on the body stand in for Tailwind's preflight, so the column is the design's 768px with its padding included.
- The design's footer-to-the-bottom (`min-h` on the page, `flex: 1` on `<main>`) is left to the task that adds `SiteFooter`. Until there is a footer, it makes no difference.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/5
<!-- SECTION:FINAL_SUMMARY:END -->
