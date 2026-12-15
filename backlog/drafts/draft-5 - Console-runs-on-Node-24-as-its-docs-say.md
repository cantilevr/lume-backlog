---
id: DRAFT-5
title: Console runs on Node 24, as its docs say
status: Draft
assignee: []
created_date: '2026-12-15T14:48:27Z'
updated_date: '2026-12-15T14:48:37Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Console's `package.json` has `engines.node: ">=24"`, and `check.yml`'s `actions/setup-node` reads it with `node-version-file`, so CI runs the newest Node that matches (Node 26 today), while Console's conventions name Node 24 LTS. Code or a dependency that needs a newer Node passes CI unnoticed, and each new Node major changes CI's runtime silently. LUME-209 fixed this in lume-cellar by pinning `engines.node` to `"24.x"`; this brings Console into step.

Not part of Cellar: Shared catalogue: to be planned into a milestone, or given an integration branch as a chore (doc-6, Tasks with no milestone).

Built from lume-console `docs/conventions.md` (the table, and CI); lume-cellar's `package.json` after LUME-209.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every CI job runs Node 24, as its setup-node log shows
- [ ] #2 package.json's engines name Node 24 alone
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
