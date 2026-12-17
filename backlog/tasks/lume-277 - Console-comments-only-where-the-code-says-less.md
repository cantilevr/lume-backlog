---
id: LUME-277
title: 'Console: comments only where the code says less'
status: Done
assignee: []
created_date: '2026-12-17T16:45:40Z'
updated_date: '2026-12-17T19:43:00Z'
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
Branched from and into `cellar/shared-catalogue`, as asked, not the task's `chore/comments`.

- Go through every comment in `src/`, `e2e/`, `scripts/` and `test/` against doc-7 (Comments) and `docs/conventions.md`.
- No doc comments (`/** */`) at all, as asked: what one held that the code can't say (a unit, a callback's contract, a constraint) becomes a `//` line in the same spot; the rest goes.
- Remove every comment that narrates the code or restates a name.
- Keep reasons and constraints, the `eslint-disable` reasons, and `scripts/version.sh`'s usage header.
- Keep `// given`, `// when`, `// then`: `docs/patterns/testing.md` rule 7 asks for them.
- Leave shadcn's components in `src/ui/` (`sidebar.tsx`) as upstream wrote them, as agreed, so they still diff cleanly against shadcn.
- If a removed comment held a reason the docs lack, move it into the docs.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Asked and agreed: no doc comments in Console, which goes further than the task's planned rule (doc comments that give a unit stay). What they held that the code can't say is now a `//` line: `Wine.alcohol`'s unit, `Wine.missing`'s codes, `OfferChange`'s new-without-id, `Account.whatsapp`'s format, the languages' order, `AccountDetailsChange`'s left-out fields, `onTyped`'s and `onKey`'s contracts, `keepFocusIn`'s when-to-call, and the one-page PDF.
- Asked and agreed: shadcn's components keep upstream's comments. `docs/conventions.md` now says both.
- Every removed comment's reason was already in the docs: the shown language (`forms.md`), the removed language's text (`forms.md`, `add-wine.md`), "Saved" beside the photo (`add-wine.md`), the address field (`shared-link.md`), the WhatsApp notice (`wines.md`), `inTurn` (`data.md`, `features.md`), the 2-second copy (`features.md`). So nothing moved into `docs/`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/77
<!-- SECTION:FINAL_SUMMARY:END -->
