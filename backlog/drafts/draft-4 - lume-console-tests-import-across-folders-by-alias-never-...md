---
id: DRAFT-4
title: 'lume-console: tests import across folders by alias, never ../'
status: Draft
assignee: []
created_date: '2026-12-21T02:35:34Z'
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

Open question: which alias reaches `test/` (`@test/`, `#test/` or another), and is it the one lume-cellar uses?

Not part of Cellar: Agents: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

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
