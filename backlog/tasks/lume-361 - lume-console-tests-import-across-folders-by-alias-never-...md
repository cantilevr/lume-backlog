---
id: LUME-361
title: 'lume-console: tests import across folders by alias, never ../'
status: Done
assignee: []
created_date: '2026-12-21T02:35:34Z'
updated_date: '2026-12-25T19:54:00Z'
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
- [x] #1 No file in lume-console imports with ../ or ..
- [x] #2 Lint fails on a ../ import in src/, test/ or a config file, and passes on a ./ import of a sibling file
- [x] #3 The tests pass unchanged apart from their imports
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `@test/` for `test/`, as in lume-cellar (LUME-362), and `@build/` for `build/`, which one test imports, beside `@/` for `src/`, in `tsconfig.app.json`'s `paths`. Vite and Vitest read them there, with `resolve.tsconfigPaths`, instead of their own copy of `@/`.
- The `../` imports in `test/` become alias ones; nothing else in the tests changes.
- ESLint refuses `..` in every file it lints, not only in `src/`: tests, end-to-end tests and config files too. `no-restricted-imports` covers `import` and `export … from`; `no-restricted-syntax` covers `import()`, in code and in types.
- `docs/conventions.md`'s imports row says so.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `test/build/headers.test.ts` imports `build/headers`, which is in neither `src/` nor `test/`. Agreed: a third alias, `@build/`.
- `no-restricted-imports` doesn't see `import()`, in code or in a type, so `../` there passed lint, in `src/` too. A `no-restricted-syntax` selector now refuses both.
- `resolve.tsconfigPaths` also resolves `@/` for the dev server and the production build, which `vite.config.ts` listed itself before.
- `tsconfig.json` keeps only `@/`, its copy of the path for tools that read the root config, such as shadcn's CLI.
- `e2e/` and the config files have no alias: they import `./support/…` and `./build/…`, which aren't `..`, and are left as they are.
- The task says `./` is only for a file in the same folder, but `src/` also imports down with it, nearly all in the features' `index.ts` (`./api/…`), as lume-cellar does. Agreed: `./` may reach a folder below, so those imports stay, and `docs/conventions.md` says so.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/90
<!-- SECTION:FINAL_SUMMARY:END -->
