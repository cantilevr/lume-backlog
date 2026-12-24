---
id: LUME-363
title: 'lume-site: imports across folders by alias, never ../'
status: To Do
assignee: []
created_date: '2026-12-21T02:35:34Z'
updated_date: '2026-12-24T01:52:07Z'
labels:
  - site
dependencies: []
type: chore
project: lume-site
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Across lume's TypeScript repos, an import reaches another folder through the repo's alias, and a relative import is only for a file in the same folder (`./...`). lume-cli (`#/`) and lume-tokens already hold to it; lume-console and lume-cellar ban `..` in `src/` only.

lume-site has no alias and no rule: 18 files make 33 `../` imports, mostly of `i18n`, `components` and `layouts`, in `.astro` and `.ts` files.

The alias is `@/` for `src/`, as in lume-console and lume-cellar.

Integration branch: chore/imports-by-alias

Docs to update: lume-site's conventions, if a document says how it imports.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No file in lume-site imports with ../ or ..
- [ ] #2 Lint fails on a ../ import in a .ts or .astro file, and passes on a ./ import of a sibling file
- [ ] #3 The site builds and its tests pass unchanged apart from their imports
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
