---
id: DRAFT-3
title: A shared UI package for Console and lume-cellar
status: Draft
assignee: []
created_date: '2026-12-15T14:39:23Z'
labels:
  - console
  - cellar
dependencies: []
type: spike
project: lume-backlog
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Console's `ui/` and lume-cellar's `ui/` both hold shadcn's components and each app's own on them, drawn from lume-tokens; two copies mean fixing and restyling them twice. This spike settles whether they move into one package, as lume-tokens did for the tokens.

It answers: a new repo (`lume-ui`?) or a second package in lume-tokens; how it's built, versioned and released, as lume-tokens is; how each app's Tailwind finds the package's classes; how its components work both as Server Components in lume-cellar and in Console's client-only Vite app (`rsc: false` today); which components move and which stay app-only (Console's `AppShell`, lume-cellar's `SiteHeader`); and how shadcn's updates by hand (Console's conventions) work from a package.

Not part of Cellar: Shared catalogue: its result plans the tasks in each repo.

Built from lume-console `docs/conventions.md` (shadcn's components), lume-cellar `docs/patterns/layout.md`, lume-tokens `docs/README.md`, doc-5.

Docs to update: a decision record, and doc-5 if it adds a package or a repo, in this task's own pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A decision record says where the shared components live, how they're built, versioned and taken by each app
- [ ] #2 It lists which of Console's and lume-cellar's ui/ components move and which stay in each app
- [ ] #3 A prototype shows one shared component rendered by lume-cellar on the server and by Console in the browser
- [ ] #4 Docs to update names the System overview's change: a new package or repo
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
