---
id: LUME-275
title: 'lume-cellar: comments only where the code says less'
status: Done
assignee: []
created_date: '2026-12-15T19:51:57Z'
updated_date: '2026-12-17T18:41:00Z'
labels:
  - cellar
dependencies: []
type: chore
project: lume-cellar
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/comments

Comments that narrate what the code does, where a value came from, or why a change was made drift from the code, and nothing checks them; that context belongs in the repo's docs or the pull request. doc-7 (Comments) says to write one only for what the code does not already say: a non-obvious constraint, a measured reason, a pointer to a doc. Agreed when planning: the rule holds for doc comments (TSDoc, KDoc) as for any other, so a doc comment that restates its name goes, and one that gives a unit, a constraint or a script's usage stays; review keeps it, not lint; a removed comment's content is dropped when it restates the code, and moves into the repo's docs when it holds a reason or constraint they lack. Generated code (jOOQ's classes, `gradlew`, `*.gen.*`) is left as it is.

lume-cellar holds about 200 lines of comments, mostly doc comments on types and fields (`/** In tenths of a percent: `135` is 13.5%. */` stays; `/** The cookie that keeps the language a buyer chose with the switch. */` on `languageCookie` goes) and notes on mocks in its tests. Its conventions do not state the rule yet.

Not part of Cellar: Shared catalogue.

Built from doc-7 (Comments); lume-cellar `src/`, `test/`, `e2e/`, `scripts/`, `docs/conventions.md`.

Docs to update: none; the repo's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 No comment narrates what the code does, where a value came from, or a change's history, doc comments included; generated code is left as it is
- [x] #2 Each remaining comment says what the code cannot: a unit, a constraint, a reason, a pointer to a doc, a script's usage
- [x] #3 What a removed comment held that the docs lack, a reason or a constraint, is in the repo's docs
- [x] #4 The repo's conventions state when a comment is written, as doc-7 does
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Go through every comment in `src/`, `test/`, `e2e/`, `scripts/` and the config files (about 200 lines, mostly TSDoc on types and fields, and notes on mocks in tests), against doc-7 (Comments) and the rules agreed on the task.
- Drop each comment that narrates what the code does, restates its name or line, says where a value came from, or tells a change's history, doc comments included.
- Keep each one that says what the code cannot: a unit, a non-obvious constraint, a measured reason, a pointer to a doc, a script's usage. Tighten the kept ones where part of them narrates.
- Where a removed comment holds a reason or constraint that `docs/` lacks, move it into the doc that covers that code (a pattern or a page doc) instead of dropping it.
- Leave generated code (`*.gen.*`) as it is.
- Add a Comments section to `docs/conventions.md` stating when a comment is written, as doc-7 does, kept by review rather than lint.
- Check: lint, type check, Vitest, build; nothing but comments and docs change.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The task names `chore/comments` as its integration branch; it's built on `cellar/shared-catalogue` instead, as asked while building it, and its pull request goes there.
- About 490 comment lines went, 47 stayed or were tightened. Nearly every function's and component's doc comment narrated what it does, and the page and pattern docs already held what it said, so they went whole. Where part of one held a reason the code needs at a specific line, that part stays as a line comment there: the request id against Sentry's Dedupe in `/_fail`, the seller's main language for a wine's preview, the caught failure in `app/i18n.ts`, the 10-second timeout set to the client's own default, Sentry's default integrations off, the palette PNG, reading the browser's address in `LanguageChoice`, the address mirrored in `FilterSelect`'s state, the arguments of `moreWines` coming from the browser.
- Kept as doc comments: units and meanings the types can't say (`alcohol`, `units`, VAT on `price`, `whatsapp`'s form and its absence, `languages`' order, no producers meaning nothing published), the numbers' reasons (pages of 200, the 50,000 limits, an hour, 8 eager cards, 600px, 1200 × 630), the empty alt texts and `aria-hidden`, `<` escaped in JSON-LD, plain links in the language switch, a published wine's one offer at least.
- Moved into the docs: why the seller's address is percent-encoded into each call (Next.js has decoded it, so `..%2Fx` would reach another of the API's paths), in `patterns/rendering.md`; no other removed comment held a reason the docs lacked.
- Tests and e2e: narration on helpers went; kept the reasons behind mocks (`next-intl/server` refusing outside a Server Component, the browser's address in `shop-layout.test.tsx`, the lazy import in `request.tsx`), `request.tsx`'s usage, `test/intersection.ts`'s reason and usage, the lossy-format tolerance, the expected sizes. `scripts/`, the `Dockerfile`, `e2e/compose.yaml` and the configs' comments are usage, pointers or reasons, and stay as they were.
- Directives stay: `eslint-disable` with its reason, `@vitest-environment`, the `Dockerfile`'s `syntax`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/28
<!-- SECTION:FINAL_SUMMARY:END -->
