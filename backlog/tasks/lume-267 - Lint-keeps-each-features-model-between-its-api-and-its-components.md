---
id: LUME-267
title: Lint keeps each feature's model between its api and its components
status: To Do
assignee: []
created_date: '2026-12-17T16:37:36Z'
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
