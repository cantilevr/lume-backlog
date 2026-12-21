---
id: DRAFT-7
title: 'lume-designs: imports across folders by alias, never ../'
status: Draft
assignee: []
created_date: '2026-12-21T02:35:34Z'
labels: []
dependencies: []
type: chore
project: lume-designs
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Across lume's TypeScript repos, an import reaches another folder through the repo's alias, and a relative import is only for a file in the same folder (`./...`). lume-cli (`#/`) and lume-tokens already hold to it; lume-console and lume-cellar ban `..` in `src/` only.

lume-designs already has `@/` for `src/`, yet 11 files make 17 `../` imports (mostly of `text` and `data`), and it has no ESLint to hold the rule.

Open question: does lume-designs take ESLint for this rule, set up like the other repos, or is the rule checked some smaller way?

Not part of Cellar: Agents: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Docs to update: lume-designs `README.md` or `CLAUDE.md`, if they list its checks.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No file in lume-designs imports with ../ or ..
- [ ] #2 CI fails on a ../ import and passes on a ./ import of a sibling file
- [ ] #3 Every design renders as it did before
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
