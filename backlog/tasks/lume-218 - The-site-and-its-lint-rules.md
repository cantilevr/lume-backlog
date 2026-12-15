---
id: LUME-218
title: The site and its lint rules
status: To Do
assignee: []
created_date: '2026-12-15T00:43:49Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-207
type: chore
project: lume-site
ordinal: 176000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `docs/conventions.md` (Astro, static, no client JavaScript; lume-tokens; Geist; the lint rules), `patterns/layout.md`, `patterns/language.md` (`/pt/` and `/en/`), `patterns/texts.md`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Its pull requests move their task's status, as LUME-4 does for the other repos, run commitlint, and use the PR template
- [ ] #2 The production build serves a page in Portuguese at `/pt/` and in English at `/en/`, drawn with lume-tokens, with no JavaScript
- [ ] #3 Each rule lume-site's conventions name fails on a violation (checked by hand in the PR)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
