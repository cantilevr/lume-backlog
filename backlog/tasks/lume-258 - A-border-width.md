---
id: LUME-258
title: A border width
status: To Do
assignee: []
created_date: '2026-12-15T15:41:41Z'
labels:
  - site
milestone: m-3
dependencies: []
type: feature
project: lume-tokens
ordinal: 180800
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

The site designs (lume-designs `src/site/Pages.tsx`) draw 1px borders: under the header, round a table and between its rows. lume-site's lint refuses any unit and any keyword width, and lume-tokens has no border width, so the site cannot draw them. The new token takes the value Tailwind gives its default border (1px), under Tailwind's own theme name if it has one, as LUME-256's tokens do, so Console and Cellar look the same with this version.

Built from lume-tokens `docs/README.md` (How it's built, The tokens, Versions: a `minor`), lume-designs `src/site/Pages.tsx`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 tokens.css and the TypeScript module carry a 1px border width
- [ ] #2 Its value is the one Tailwind gives its default border, so Console and Cellar look the same with this version as before
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
