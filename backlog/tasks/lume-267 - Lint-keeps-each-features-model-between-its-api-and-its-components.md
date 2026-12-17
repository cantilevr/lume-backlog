---
id: LUME-267
title: Lint keeps each feature's model between its api and its components
status: Done
assignee: []
created_date: '2026-12-17T16:37:36Z'
updated_date: '2026-12-17T19:20:00Z'
labels:
  - console
dependencies:
  - LUME-266
type: chore
project: lume-console
ordinal: 216000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Integration branch: chore/feature-models

The last of three: once LUME-265 and LUME-266 give every feature its `model/`, lint keeps the boundaries, as lume-cellar's does with `eslint-plugin-boundaries` (lume-cellar `docs/conventions.md`, Rules lint enforces), and Console's docs describe the layering. Unlike lume-cellar's, Console's components and pages may call their feature's `api/` hooks: what they may not take from `api/` is a type.

Not part of Cellar: Shared catalogue.

Built from lume-console `docs/patterns/features.md`, `docs/conventions.md`, `docs/patterns/testing.md`, `eslint.config.js`; lume-cellar `docs/patterns/layout.md`, `docs/conventions.md`, `eslint.config.js`.

Docs to update: none; Console's own docs change in its pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Lint refuses a type imported from a feature's `api/` into its `components/` or `pages/`, or into the shell
- [x] #2 Lint refuses anything but models imported into a `model/`
- [x] #3 Console's `features.md`, `conventions.md` and `testing.md` describe the layering as lume-cellar's `layout.md` does, and say where Console differs: its components and pages call `api/`'s hooks
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Integration branch: `cellar/shared-catalogue`, as the user asked (LUME-265 and LUME-266 merged there), though the task names `chore/feature-models`.

Lint, in `eslint.config.js`:

- `eslint-plugin-boundaries` splits a feature into `feature-model`, `feature-api`, `feature-components`, `feature-pages`, `feature-storage` and the rest (`index.ts`, `messages/`), as lume-cellar's does:
  - `model/` imports only its own `model/`, another feature's `index.ts`, and `platform/` (Console differs: `Language` is `platform/`'s).
  - `api/` imports its own `api/`, `model/` and `storage/`, `platform/`, another feature's `index.ts`.
  - `components/` and `pages/` import their own `components/`, `pages/`, `model/` and `api/`, `platform/`, `ui/`, another feature's `index.ts`. Console differs from lume-cellar: they call `api/`'s hooks.
  - `storage/` imports nothing but externals.
- `no-restricted-syntax` (`noApiTypes`) in `components/`, `pages/`, `app/shell/` and each feature's `index.ts` refuses a type from a feature's `api/`, written `./api/` or `@/features/…/api/`: `import type`, an inline `type` specifier, `import("…/api/…")` as a type, `export type … from`, `export { type … } from`, and `export *` from `api/`. Boundaries counts `import { useX, type X }` as a value, so it can't tell them apart; `verbatimModuleSyntax` makes every type import say `type`.

Code it moves, as agreed:

- `HomeModule` and `NamedOnlyIn` from `account/api/load-home.ts` to `account/model/home-module.ts`.
- `WineCounts` from `cellar/api/use-wine-counts.ts` to `cellar/model/wine.ts`.
- `cellar/components/wine-name.ts` and `missing-text.ts`, which `api/` imported, to `cellar/model/`, with their tests.

Docs: `features.md` (a feature's layers, what each imports, where Console differs), `conventions.md` (Rules lint enforces, a table as lume-cellar's), `testing.md` (a model's test).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: a `model/` may import `platform/` (for `Language`); `HomeModule`, `NamedOnlyIn` and `WineCounts` go into their feature's `model/`; `wine-name.ts` and `missing-text.ts` go into `cellar/model/`; `storage/` stays a layer of its own, which `api/` imports.
- `app/` still imports any part of a feature, as before; the shell's types are kept by the views' rule (a direct import) and the `index.ts` rule (through the index).
- `storage/` imports only externals: nothing needed more, so lint gives it nothing more.
- Review (fresh reviewer, three rounds, all points settled): it found `api/` types still reachable through re-exports, `export *`, the `@/` path in `index.ts` and `import()` types, now all refused; the docs claimed all of `app/` was held, now narrowed to the shell, which is what the criterion asks. A `model/` may import another feature's `index.ts`, as in lume-cellar: kept, and both docs say so.
- `app/` outside the shell may still take a type from `api/`; the criterion names only the shell.
- No lint rule in Console has a test, and `testing.md` names none, so the criteria below are checked with probe files, not tested.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/75
<!-- SECTION:FINAL_SUMMARY:END -->
