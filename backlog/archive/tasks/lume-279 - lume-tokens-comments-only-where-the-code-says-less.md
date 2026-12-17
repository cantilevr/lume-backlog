---
id: LUME-279
title: 'lume-tokens: comments only where the code says less'
status: In Review
assignee: []
created_date: '2026-12-17T16:45:57Z'
updated_date: '2026-12-17T18:34:35Z'
labels: []
dependencies: []
type: chore
project: lume-tokens
ordinal: 226000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/comments

Comments that narrate what the code does, where a value came from, or why a change was made drift from the code, and nothing checks them; that context belongs in the repo's docs or the pull request. doc-7 (Comments) says to write one only for what the code does not already say: a non-obvious constraint, a measured reason, a pointer to a doc. Agreed when planning: the rule holds for doc comments (TSDoc, KDoc) as for any other, so a doc comment that restates its name goes, and one that gives a unit, a constraint or a script's usage stays; review keeps it, not lint; a removed comment's content is dropped when it restates the code, and moves into the repo's docs when it holds a reason or constraint they lack. Generated code (jOOQ's classes, `gradlew`, `*.gen.*`) is left as it is.

lume-tokens holds three comment lines, `scripts/version.sh`'s header. Its docs do not state the rule yet.

Not part of Cellar: Shared catalogue.

Built from doc-7 (Comments); lume-tokens `scripts/version.sh`, `docs/README.md`.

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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `scripts/version.sh`'s header is the repo's only comment. Its usage and output lines stay: they are the script's usage. Its first line, what the script computes, is said by `docs/README.md` (Checks and releases); it shrinks to the pointer to doc-6's lume-tokens labels.
- `docs/README.md` gains a "Comments" section stating doc-7's rule: a comment only for what the code does not say (a unit, a constraint, a reason, a pointer to a doc, a script's usage), doc comments included; nothing narrated, no origin or history; reasons go into these docs; generated code left as it is.
- Branches from and merges into `cellar/shared-catalogue`, as asked, in place of the task's `chore/comments`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The task names `chore/comments` as its integration branch; on request it branches from and merges into `cellar/shared-catalogue` instead.
- No workflow, config or TypeScript file holds a comment, and no token carries a `$description`. The pull request template's HTML comments are instructions for filling it in, so they stay.
- The Comments section states doc-7's rule whole, credited to doc-7. LUME-279's agreed additions are listed apart, so the section doesn't credit doc-7 with more than it says.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Dropped: not doing it. https://github.com/cantilevr/lume-tokens/pull/10 closed unmerged.
<!-- SECTION:FINAL_SUMMARY:END -->
