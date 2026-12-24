---
id: LUME-362
title: 'lume-cellar: tests import across folders by alias, never ../'
status: To Do
assignee: []
created_date: '2026-12-21T02:35:34Z'
updated_date: '2026-12-24T01:52:07Z'
labels:
  - cellar
dependencies: []
type: chore
project: lume-cellar
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Across lume's TypeScript repos, an import reaches another folder through the repo's alias, and a relative import is only for a file in the same folder (`./...`). lume-cli (`#/`) and lume-tokens already hold to it; lume-console and lume-cellar ban `..` in `src/` only.

lume-cellar's `no-restricted-imports` on `..` (`noParentImports` in `eslint.config.js`) covers `src/` but not `test/`, where 9 files make 22 `../` imports, mostly of `test/builders` and `api`.

`@test/` reaches `test/` (`import { ... } from "@test/builders"`), beside `@/` for `src/`, the same in lume-console and lume-cellar.

Integration branch: chore/imports-by-alias

Docs to update: lume-cellar `docs/conventions.md`, the Imports line.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No file in lume-cellar imports with ../ or ..
- [ ] #2 Lint fails on a ../ import in src/, test/ or a config file, and passes on a ./ import of a sibling file
- [ ] #3 The tests pass unchanged apart from their imports
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
