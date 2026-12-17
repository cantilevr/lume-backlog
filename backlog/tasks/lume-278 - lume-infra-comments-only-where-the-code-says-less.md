---
id: LUME-278
title: 'lume-infra: comments only where the code says less'
status: To Do
assignee: []
created_date: '2026-12-17T16:45:54Z'
labels: []
dependencies: []
type: chore
project: lume-infra
ordinal: 225000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/comments

Comments that narrate what the code does, where a value came from, or why a change was made drift from the code, and nothing checks them; that context belongs in the repo's docs or the pull request. doc-7 (Comments) says to write one only for what the code does not already say: a non-obvious constraint, a measured reason, a pointer to a doc. Agreed when planning: the rule holds for doc comments (TSDoc, KDoc) as for any other, so a doc comment that restates its name goes, and one that gives a unit, a constraint or a script's usage stays; review keeps it, not lint; a removed comment's content is dropped when it restates the code, and moves into the repo's docs when it holds a reason or constraint they lack. Generated code (jOOQ's classes, `gradlew`, `*.gen.*`) is left as it is.

lume-infra holds about 14 comment lines: the headers of `bootstrap/` and `scripts/` (how each is run, what it reads) and the note in `charts/lume-api/values.yaml`. Its conventions do not state the rule yet.

Not part of Cellar: Shared catalogue.

Built from doc-7 (Comments); lume-infra `bootstrap/`, `scripts/`, `charts/`, `terraform/`, `docs/conventions.md`.

Docs to update: none; the repo's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No comment narrates what the code does, where a value came from, or a change's history, doc comments included; generated code is left as it is
- [ ] #2 Each remaining comment says what the code cannot: a unit, a constraint, a reason, a pointer to a doc, a script's usage
- [ ] #3 What a removed comment held that the docs lack, a reason or a constraint, is in the repo's docs
- [ ] #4 The repo's conventions state when a comment is written, as doc-7 does
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
