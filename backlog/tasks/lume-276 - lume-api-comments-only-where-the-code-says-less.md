---
id: LUME-276
title: 'lume-api: comments only where the code says less'
status: To Do
assignee: []
created_date: '2026-12-17T16:45:37Z'
labels: []
dependencies: []
type: chore
project: lume-api
ordinal: 223000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/comments

Comments that narrate what the code does, where a value came from, or why a change was made drift from the code, and nothing checks them; that context belongs in the repo's docs or the pull request. doc-7 (Comments) says to write one only for what the code does not already say: a non-obvious constraint, a measured reason, a pointer to a doc. Agreed when planning: the rule holds for doc comments (TSDoc, KDoc) as for any other, so a doc comment that restates its name goes, and one that gives a unit, a constraint or a script's usage stays; review keeps it, not lint; a removed comment's content is dropped when it restates the code, and moves into the repo's docs when it holds a reason or constraint they lack. Generated code (jOOQ's classes, `gradlew`, `*.gen.*`) is left as it is.

lume-api holds about 110 hand-written comment lines: script headers, `//` lines in `clients/scripts/extras.ts`, and doc comments. Its conventions state the rule already.

Not part of Cellar: Shared catalogue.

Built from doc-7 (Comments); lume-api `src/`, `clients/`, `emails/`, `scripts/`, `docs/conventions.md`.

Docs to update: none; the repo's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No comment narrates what the code does, where a value came from, or a change's history, doc comments included; generated code is left as it is
- [ ] #2 Each remaining comment says what the code cannot: a unit, a constraint, a reason, a pointer to a doc, a script's usage
- [ ] #3 What a removed comment held that the docs lack, a reason or a constraint, is in the repo's docs
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
