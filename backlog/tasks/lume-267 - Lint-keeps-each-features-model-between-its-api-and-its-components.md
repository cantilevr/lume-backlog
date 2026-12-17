---
id: LUME-267
title: Lint keeps each feature's model between its api and its components
status: In Progress
assignee: []
created_date: '2026-12-17T16:37:36Z'
updated_date: '2026-12-17T19:04:00Z'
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
- [ ] #1 Lint refuses a type imported from a feature's `api/` into its `components/` or `pages/`, or into the shell
- [ ] #2 Lint refuses anything but models imported into a `model/`
- [ ] #3 Console's `features.md`, `conventions.md` and `testing.md` describe the layering as lume-cellar's `layout.md` does, and say where Console differs: its components and pages call `api/`'s hooks
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Integration branch: `cellar/shared-catalogue`, as the user asked (LUME-265 and LUME-266 merged there), though the task names `chore/feature-models`.

Lint, in `eslint.config.js`:

- `eslint-plugin-boundaries` splits a feature into `feature-model` (`model/`), `feature-api` (`api/`), `feature-views` (`components/`, `pages/`) and the rest (`index.ts`, `messages/`, `storage/`), as lume-cellar's does:
  - `model/` imports only its own feature's `model/`, another feature's `index.ts`, and `platform/` (Console differs: `Language` is `platform/`'s); externals stay allowed everywhere.
  - `api/` imports its own `api/` and `model/`, `platform/`, another feature's `index.ts`.
  - `components/` and `pages/` import their own `components/`, `pages/`, `model/` and `api/`, `platform/`, `ui/`, another feature's `index.ts`. Console differs from lume-cellar: they call `api/`'s hooks.
- `no-restricted-syntax` in `components/`, `pages/` and `app/shell/` refuses a type imported from a feature's `api/` (`import type`, and an inline `type` specifier: boundaries counts `import { useX, type X }` as a value, so it can't tell them apart). `verbatimModuleSyntax` makes every type import say `type`.
- `no-restricted-syntax` in a feature's `index.ts` refuses a type exported from `./api/`, so the shell, which reaches a feature only through it, gets no `api/` type.

Code it moves, as agreed:

- `HomeModule` and `NamedOnlyIn` from `account/api/load-home.ts` to `account/model/home-module.ts`.
- `WineCounts` from `cellar/api/use-wine-counts.ts` to `cellar/model/wine.ts`.

Docs: `features.md` (the feature's layers and what each imports, the diagram), `conventions.md` (Rules lint enforces, a table as lume-cellar's), `testing.md` (where a model's tests sit, if anything changes).
<!-- SECTION:PLAN:END -->
