---
id: LUME-277
title: 'Console: comments only where the code says less'
status: In Progress
assignee: []
created_date: '2026-12-17T16:45:40Z'
updated_date: '2026-12-17T19:33:00Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
ordinal: 224000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/comments

Comments that narrate what the code does, where a value came from, or why a change was made drift from the code, and nothing checks them; that context belongs in the repo's docs or the pull request. doc-7 (Comments) says to write one only for what the code does not already say: a non-obvious constraint, a measured reason, a pointer to a doc. Agreed when planning: the rule holds for doc comments (TSDoc, KDoc) as for any other, so a doc comment that restates its name goes, and one that gives a unit, a constraint or a script's usage stays; review keeps it, not lint; a removed comment's content is dropped when it restates the code, and moves into the repo's docs when it holds a reason or constraint they lack. Generated code (jOOQ's classes, `gradlew`, `*.gen.*`) is left as it is.

Console holds about 30 comment lines: doc comments on helpers (`file-refusal.ts`, `photo-field.tsx`, `use-wine-languages.ts`) and in `e2e/support/`, and `scripts/version.sh`'s header. Its conventions state the rule already.

Not part of Cellar: Shared catalogue.

Built from doc-7 (Comments); lume-console `src/`, `e2e/`, `scripts/`, `docs/conventions.md`.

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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Branched from and into `cellar/shared-catalogue`, as asked, not the task's `chore/comments`.

- Go through every comment in `src/`, `e2e/` and `scripts/` (about 50 files hold one), doc comments included, against doc-7 (Comments) and `docs/conventions.md`.
- Remove a comment that restates its name or narrates the code: e.g. `/** What adding a wine sends. */`, `// An address as people read it: without "https://".`, the component summaries in `ui/` (`text-link`, `notice-alert`, `link-row`, `copyable-link`, `use-copied`), most of `model/*.ts`'s type headers.
- Keep one that says what the code can't: a unit (`In tenths of a percent`, `An amount in cents`, `size in MB to one decimal, rounded up`), a constraint or reason (`use-saved-for`'s live region, `formats-field`'s label comparison, `use-lume-form`'s focus order, `in-turn`'s failure handling, `cellar.spec.ts`'s headless PDF), the `eslint-disable` reasons, and `scripts/version.sh`'s usage header.
- Keep `// given`, `// when`, `// then` in tests: `docs/patterns/testing.md` rule 7 asks for them.
- A removed comment holding a reason or constraint the docs lack moves into the page doc or pattern it belongs to.
- Generated code is left as it is.
<!-- SECTION:PLAN:END -->
