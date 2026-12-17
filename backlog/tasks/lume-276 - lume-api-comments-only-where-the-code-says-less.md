---
id: LUME-276
title: 'lume-api: comments only where the code says less'
status: Done
assignee: []
created_date: '2026-12-17T16:45:37Z'
updated_date: '2026-12-17T18:58:00Z'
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
- [x] #1 No comment narrates what the code does, where a value came from, or a change's history, doc comments included; generated code is left as it is
- [x] #2 Each remaining comment says what the code cannot: a unit, a constraint, a reason, a pointer to a doc, a script's usage
- [x] #3 What a removed comment held that the docs lack, a reason or a constraint, is in the repo's docs
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Go through every hand-written comment in `src/`, `clients/`, `emails/` and `scripts/` (jOOQ's generated classes, `gradlew` and `*.gen.*` left as they are) against doc-7 (Comments) and the agreed rule:

- A comment, doc comments included, that restates its name or narrates what the code does goes.
- One that gives a constraint, a reason, a pointer to a doc or a script's usage stays, trimmed to that part where the rest narrates.
- What a removed comment held that the docs lack, a reason or a constraint, moves into the module's docs.
- The `// given`, `// when`, `// then` markers stay: `docs/patterns/testing.md` asks for them.

`docs/conventions.md` already states the rule, enforced by review; it changes only if this pass finds it unclear.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Branched from and merging into `cellar/shared-catalogue`, as asked, although the task names `chore/comments`.
- At first I kept the KDoc that stated a behaviour; the user pointed out it was still useless. Script headers, `clients/scripts/extras.ts` and the SQL header hold usage and reasons and stay. Of those first kept, almost every hand-written comment held a constraint, a reason, a pointer or a script's usage: the script headers, `clients/scripts/extras.ts`, the `V2__list_the_sellers.sql` header, and most KDoc. None narrated a value's origin or a change's history.
- A doc comment that only restates what `docs/modules/` already says about that class or method is useless too, even when it states a constraint: it duplicates the module doc and drifts from it. So every KDoc in `src/main` went, and the test helpers' KDoc went except where it gives a reason the test can't show (the shared-prefix setup), a pointer, or what an unnamed `Pair` or a `like` pattern holds.
- Everything the removed parts held is already in `docs/modules/` (account and cellar `application.md`, cellar `web.md`, `use-cases/list-sellers.md`, listing `application.md`), so no doc changed.
- `emails/` has no comments, and the `src/test/resources/architecture/qualified-names/` comments are test data.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/105
<!-- SECTION:FINAL_SUMMARY:END -->
