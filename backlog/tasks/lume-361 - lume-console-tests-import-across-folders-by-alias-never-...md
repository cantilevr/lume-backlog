---
id: LUME-361
title: 'lume-console: tests import across folders by alias, never ../'
status: In Progress
assignee: []
created_date: '2026-12-21T02:35:34Z'
updated_date: '2026-12-25T19:34:00Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Across lume's TypeScript repos, an import reaches another folder through the repo's alias, and a relative import is only for a file in the same folder (`./...`). lume-cli (`#/`) and lume-tokens already hold to it; lume-console and lume-cellar ban `..` in `src/` only.

lume-console's `no-restricted-imports` on `..` (`noParentImports` in `eslint.config.js`) covers `src/` but not `test/`, where 81 files make 160 `../` imports, 158 of them of `test/builders`.

`@test/` reaches `test/` (`import { ... } from "@test/builders"`), beside `@/` for `src/`, the same in lume-console and lume-cellar.

Integration branch: chore/imports-by-alias

Docs to update: lume-console `docs/conventions.md`, where it says how imports cross folders.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No file in lume-console imports with ../ or ..
- [ ] #2 Lint fails on a ../ import in src/, test/ or a config file, and passes on a ./ import of a sibling file
- [ ] #3 The tests pass unchanged apart from their imports
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `@test/` for `test/`, as in lume-cellar (LUME-362), and `@build/` for `build/`, which one test imports, beside `@/` for `src/`, in `tsconfig.app.json`'s `paths`. Vite and Vitest read them there, with `resolve.tsconfigPaths`, instead of their own copy of `@/`, if that resolves everything; otherwise the aliases are listed in `vite.config.ts`.
- The `../` imports in `test/` become alias ones; nothing else in the tests changes.
- ESLint refuses `..` in every file it lints, not only in `src/`: tests, end-to-end tests and config files too. `no-restricted-imports` covers `import` and `export … from`; `no-restricted-syntax` covers `import()`, in code and in types.
- `docs/conventions.md`'s imports row says so.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `test/build/headers.test.ts` imports `build/headers`, which is in neither `src/` nor `test/`. Agreed: a third alias, `@build/`.
<!-- SECTION:NOTES:END -->
