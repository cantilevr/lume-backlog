---
id: LUME-256
title: Spacing, type, the column and the breakpoint
status: To Do
assignee: []
created_date: '2026-12-15T14:27:59Z'
labels:
  - site
milestone: m-3
dependencies: []
type: feature
project: lume-tokens
ordinal: 180400
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

lume-site styles in plain CSS, where every value is a lume-tokens variable, and lume-tokens holds only colours, `--font-sans`, `--radius` and `--control-height`. The new tokens are the steps the site designs use (lume-designs `src/site/Pages.tsx`), with the values of Tailwind's default theme, in px, and under Tailwind's own theme names, so that in Console and Cellar the tokens' values win over Tailwind's:
- spacing: the base `--spacing` (4px), which Tailwind multiplies, and the steps lume-site uses, `--spacing-<n>` (lume-site's lint refuses `calc()`);
- `--text-<size>` with `--text-<size>--line-height`, `--font-weight-semibold`, `--leading-relaxed`, `--tracking-tight`;
- `--container-3xl`, the column;
- the breakpoint, as `@custom-media --breakpoint-md (min-width: 768px)`, since a media query can't read a variable.

The TypeScript module exports each one too. How Console and Cellar take spacing and the breakpoint from these tokens is in their own drafts.

Built from lume-tokens `docs/README.md` (How it's built, The tokens, Versions: a `minor`), lume-designs `src/site/Pages.tsx`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 tokens.css and the TypeScript module carry a 4px spacing base and the spacing steps the site designs use: 4, 6, 8, 12, 16, 20, 24, 32 and 40px
- [ ] #2 They carry the text sizes the site designs use (xs, sm, base, lg, xl, 2xl and 3xl), each with its line height, a semibold weight, a relaxed line height and a tight letter spacing
- [ ] #3 They carry a 768px column, and tokens.css declares a 768px breakpoint as a custom media query
- [ ] #4 Each value is the one Tailwind's default theme gives, so Console and Cellar look the same with this version as before
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
