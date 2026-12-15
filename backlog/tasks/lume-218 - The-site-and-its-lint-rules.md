---
id: LUME-218
title: The site and its lint rules
status: Done
assignee: []
created_date: '2026-12-15T00:43:49Z'
updated_date: '2026-12-15T14:23:00Z'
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
- [x] #1 Its pull requests move their task's status, as LUME-4 does for the other repos, run commitlint, and use the PR template
- [x] #2 The production build serves a page in Portuguese at `/pt/` and in English at `/en/`, drawn with lume-tokens, with no JavaScript
- [x] #3 Each rule lume-site's conventions name fails on a violation (checked by hand in the PR)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- PR plumbing as lume-console's: `report-task-status.yml` calling lume-backlog's reusable workflow, `commitlint.yml` on the commits and the title, `commitlint.config.mjs` and the `commit-msg` hook in `.githooks/`. The PR template is already in the repo.
- An Astro site, `output: 'static'`, `site` `https://lumeserve.com`, TypeScript `strict`, pnpm on Node 24.
- `src/layouts/Page.astro`: `<html lang>` (`pt-PT` or `en-GB`), the title, and the global styles (Geist from `@fontsource-variable/geist`, `@cantilevr/lume-tokens/tokens.css`, and body colours and font from tokens).
- `src/pages/pt/index.astro` and `src/pages/en/index.astro`: the layout around "lume", a placeholder the home page task replaces.
- Lint as `docs/conventions.md` names it: ESLint (typescript-eslint, eslint-plugin-astro, import-x, simple-import-sort), Stylelint (declaration-strict-value) over `src/styles/` and every `.astro` `<style>`, and Prettier with prettier-plugin-astro.
- Each rule checked with temporary violation files.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: components style themselves in a scoped `<style>`, which Stylelint checks through `postcss-html`; `docs/conventions.md` and `docs/patterns/layout.md` say so. Until the home page task, `/pt/` and `/en/` show only "lume", with no header or footer.
- Review closed more ways around "every style comes from a token". Colours and lengths are refused by value, not by a list of properties:
  - no unit, no hex or named colour;
  - no colour, maths or gradient function, and no `env()`;
  - no system colour and no keyword border width;
  - no custom property declared, and no `var()` fallback;
  - every `var(--...)` must name a variable in lume-tokens' `tokens.css`;
  - font properties must be a `var()`.
- Review also closed the ways a script could still ship: `set:html` and `is:raw` are refused, and `define:vars` too, since it declares custom properties.
- `pnpm lint` runs Stylelint even when ESLint fails, and fails if either does.
- `typescript-eslint` is pinned to 8.74.0 and `eslint-plugin-import-x` to 4.18.1, Console's versions, so that no release-age exclusions are needed. `stylelint-value-no-unknown-custom-properties` is pinned to 6.1.1, since 7.0.0 needs a Stylelint newer than 18.
- `tseslint.config` is deprecated, and `no-deprecated` caught it, so the config uses ESLint's `defineConfig`.
- **Missing tokens, decided by the user:** lume-tokens holds only colours, `--font-sans`, `--radius` and `--control-height`, so these rules leave no way to write:
  - the 72-character measure that `docs/patterns/layout.md` asks for;
  - spacing, or a font size, weight or line height;
  - a media-query breakpoint, since a media query can't take a `var()`.

  The user chose to add these tokens to lume-tokens, rather than allow exceptions or change the docs. That is lume-tokens work, outside this task, and the header, footer and home page tasks need it first.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/2
<!-- SECTION:FINAL_SUMMARY:END -->
