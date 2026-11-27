---
id: LUME-6
title: Build the tokens
status: To Do
assignee: []
created_date: '2026-11-27T01:11:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-4
type: chore
project: lume-tokens
ordinal: 6000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty. The web apps and the emails take their look from one package.

Built from: lume-tokens docs/README.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `pnpm build` writes `tokens.css` with every token in docs/README.md under its CSS variable, and `--control-height` 44px under `[data-pointer="touch"]`
- [ ] #2 It writes a TypeScript module exporting `color`, `radius`, `size` and `font`, each token in camelCase (`color.primaryForeground`), with `size.control` 36px and `size.controlTouch` 44px
- [ ] #3 The build's outputs are never committed
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
