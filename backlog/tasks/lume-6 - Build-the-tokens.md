---
id: LUME-6
title: Build the tokens
status: In Review
assignee: []
created_date: '2026-11-27T01:11:00Z'
updated_date: '2026-11-28T12:17:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Source in `tokens/*.json`, W3C format (`$value`, `$type`), one file per group: `color`, `radius`, `size`, `font`. Every row of the tokens table in `docs/README.md` becomes a token; `size.control-touch` (44px) holds the touch height.
- Each token names its CSS variable in `$extensions` (`--radius`, `--control-height`, ...), and `size.control-touch` also names its selector, `[data-pointer="touch"]`, so the source reads like the docs' table.
- `build.ts` runs Style Dictionary 4 with two custom formats, writing to `dist/` (git-ignored):
  - `dist/tokens.css`: `:root { --background: #ffffff; ... }`, then `[data-pointer="touch"] { --control-height: 44px; }`
  - `dist/index.js` and `dist/index.d.ts`: `color`, `radius`, `size`, `font`, each token in camelCase, values as strings
- `package.json`: `@cantilevr/lume-tokens`, `exports` for `.` and `./tokens.css`, `files: ["dist"]`, GitHub Packages as its registry. Publishing itself is LUME-7.
- Tests with `node --test`, after the build: they read the tokens table from `docs/README.md` and check every token is in `tokens.css` under its variable and in the module under its camelCase name, and that `dist/` is git-ignored.
- Also adds `.github/workflows/report-task-status.yml`, agreed with you, so this task's status follows this pull request; LUME-7 adds the rest of CI.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- "A TypeScript module" is published as `dist/index.js` with `dist/index.d.ts`, not a `.ts` file: Node won't strip types from a file under `node_modules`, and `lume-api/emails/` imports it at run time.
- The values pass through Style Dictionary untransformed: the source already holds them as the outputs show them (hex, px, the font stack as a string), so the formats only lay them out.
- `build.ts` and the tests are TypeScript run by Node's own type stripping; no compiler yet. LUME-7's CI adds the type check.
- The touch height is a token of its own, `size.control-touch`, so the module can export `size.controlTouch`; in CSS it sets `--control-height` under `[data-pointer="touch"]`. `docs/README.md` "How it's built" now says so, and names the scripts.
- `docs/README.md` counts 29 tokens; the test asserts that count, so a table it can't parse fails rather than passing empty.
<!-- SECTION:NOTES:END -->
