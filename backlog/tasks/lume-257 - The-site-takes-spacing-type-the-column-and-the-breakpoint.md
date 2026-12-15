---
id: LUME-257
title: The site takes spacing, type, the column and the breakpoint
status: To Do
assignee: []
created_date: '2026-12-15T14:28:02Z'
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
