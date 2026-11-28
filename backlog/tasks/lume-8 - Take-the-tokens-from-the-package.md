---
id: LUME-8
title: Take the tokens from the package
status: In Progress
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-28T13:49:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-7
type: chore
project: lume-designs
ordinal: 8000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-designs README.md "What a design is"; lume-tokens docs/README.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The page designs import @cantilevr/lume-tokens' tokens.css, and the email designs its TypeScript module, instead of their copied values, and look the same
- [ ] #2 The email designs' buttons use `size.controlTouch`, 44px
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add `.npmrc` with `@cantilevr:registry=https://npm.pkg.github.com` (no token; each clone's own `~/.npmrc` holds a `read:packages` one) and install `@cantilevr/lume-tokens` 0.1.0.
- `src/index.css`: `@import "@cantilevr/lume-tokens/tokens.css";` before the theme; delete the copied token values from `:root` and the `[data-pointer="touch"]` control height, which tokens.css now sets. shadcn's chart colours and its `.dark` block aren't tokens and stay. Drop the theme's own `--font-sans`, so the token's stack applies.
- The emails: delete `src/emails/tokens.ts` and import `color`, `font`, `radius` and `size` from `@cantilevr/lume-tokens`; the button's height becomes `size.controlTouch`, 44px.
- README "What a design is" and "Setup": the values are imported from the package, and installing needs the token.
- "Look the same": headless Chrome screenshots of every state, both languages, laptop and tablet, before and after, compared pixel for pixel.
<!-- SECTION:PLAN:END -->
