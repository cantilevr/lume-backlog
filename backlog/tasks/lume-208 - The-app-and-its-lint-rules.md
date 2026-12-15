---
id: LUME-208
title: The app and its lint rules
status: Done
assignee: []
created_date: '2026-12-15T00:43:23Z'
updated_date: '2026-12-15T14:37:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-207
type: chore
project: lume-cellar
ordinal: 166000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-cellar `docs/conventions.md` (stack, Running, the lint rules), `patterns/layout.md` (the tree, `%5Fhealth/route.ts`), `patterns/language.md` (messages in both languages).

Console's lint rules are the model; the rule that pages and components are made only of `ui/`'s is Console's own.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Its pull requests move their task's status, as LUME-4 does for the other repos
- [x] #2 The production build serves a page drawn with lume-tokens, with its text in Portuguese and in English
- [x] #3 A message missing in one language fails the type check (checked by hand in the PR)
- [x] #4 The health path answers 200
- [x] #5 Console's lint rules apply, with its rule that pages and components are made only of `ui/`'s components; each rule fails on a violation (checked by hand in the PR)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/conventions.md` (Tools, Running), `patterns/layout.md` (the tree, `%5Fhealth/route.ts`), `patterns/language.md` (messages in both languages), with Console's config as the model.

- **The app:** Next.js 16 (App Router, `output: "standalone"`), React 19, TypeScript strict, pnpm and Node 24 as Console pins them; `.npmrc` for `@cantilevr` packages; `.githooks/commit-msg` and `commitlint.config.mjs` copied from Console.
- **Tokens and `ui/`:** Tailwind 4 and shadcn, `src/ui/index.css` importing `@cantilevr/lume-tokens/tokens.css` as Console's does, Geist through `@fontsource-variable/geist`. `ui/` gets what the first page needs: `Document` (`<html>`, `<body>`, the CSS), shadcn's `Empty`, and `PageMessage` on it.
- **The first page:** `app/not-found.tsx`, "Page not found" / "Página não encontrada" (`pageNotFound`, `pages/not-found.md`), which `/` and every other address reach. LUME-216 adds the headers, noindex and the axe check.
- **Language:** next-intl, its request config in `src/app/i18n.ts`, the language's choice in `src/platform/i18n/`; until the language task, it picks the first of `Accept-Language`'s languages, by `q`, that's Portuguese or English, otherwise Portuguese. The root layout sets `<html lang>` `pt-PT` or `en-GB`.
- **Messages checked by the type check:** `app/i18n.ts` gathers them, as Console's does, and makes each language's file `satisfies` the other's, so a key missing in either fails `tsc`; next-intl's `AppConfig` takes `pt.json`'s type, so `t()`'s keys are typed.
- **`/_health`:** `src/app/%5Fhealth/route.ts`, a `GET` answering 200 with no body, calling nothing.
- **Layout (agreed in this task):** `app/` (thin routes), `features/<feature>/` (`shop`, `catalogue`, `wine`, `cart`, each with `index.ts`, `model/`, `api/`, `components/`, `messages/`), `platform/` (the API client's setup, i18n), `ui/`. A feature's `model/` is the contract between its `api/` and its `components/`.
- **Lint:** Console's `eslint.config.js` and rules, with boundaries for that layout, and Console's rule that pages (`app/**/*.tsx`) and feature components use no HTML element and pass no `className` or `style`; Next.js's own plugin added. Console's permission and `useAction` rules are left out: lume-cellar has no permissions or actions of that kind.
- **Task status:** `.github/workflows/report-task-status.yml`, calling `lume-backlog`'s `send-task-status.yml`, as LUME-4 set up for the other repos.
- **Tests:** Vitest for the language's choice; Playwright against the production build for the page in both languages and the health path (CI runs them from LUME-209). Hand checks below for the type check and each lint rule.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **Layout rethought, with the user:** the old tree had `cart/` beside `api/`, `i18n/` and `components/`; features and layers are now apart, as in Console. `layout.md`, `rendering.md`, `language.md` and `conventions.md` (new "Rules lint enforces") follow.
- **next-intl's `AppConfig` augmentation** only applies when the augmenting file imports from `next-intl` itself; the app imports only `next-intl/server`, so `app/i18n.ts` has `import type {} from "next-intl"`. Without it TypeScript reports "module 'next-intl' cannot be found" (TS2664), on TypeScript 5.9, 6 and 7.
- **pnpm build scripts:** next-intl's unused message extractor brings `@parcel/watcher` and `@swc/core`; their scripts stay off in `pnpm-workspace.yaml` (`allowBuilds`), `sharp`'s on for `next/image`.
- **Messages are gathered in `app/i18n.ts`** (agreed after review): `platform/` may import only `platform/` and `ui/`, so it can't gather the features' messages; `app/` takes them from each feature's `index.ts`.
- **`proxy.ts` and `instrumentation.ts`** aren't in lint's boundaries yet (`no-unknown-files` would refuse them): the tasks that add them, LUME-216 and LUME-217, classify them.
- **`pnpm build`** copies `.next/static` into the standalone output, so `pnpm start` serves the build as the image will.
- **Review:** a fresh-context reviewer raised 10 findings; all settled (lint holes closed, docs aligned, unneeded code dropped, `q` parsed case-insensitively). One, where to gather messages, was settled by the user.
- Out of scope, raised by the user, to become drafts: a shared UI package for Console and lume-cellar; restructuring Console to match this layout.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/3
<!-- SECTION:FINAL_SUMMARY:END -->
