---
id: LUME-256
title: Spacing, type, the column and the breakpoint
status: Done
assignee: []
created_date: '2026-12-15T14:27:59Z'
updated_date: '2026-12-15T15:24:00Z'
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
- [x] #1 tokens.css and the TypeScript module carry a 4px spacing base and the spacing steps the site designs use: 4, 6, 8, 12, 16, 20, 24, 32 and 40px
- [x] #2 They carry the text sizes the site designs use (xs, sm, base, lg, xl, 2xl and 3xl), each with its line height, a semibold weight, a relaxed line height and a tight letter spacing
- [x] #3 They carry a 768px column, and tokens.css declares a 768px breakpoint as a custom media query
- [x] #4 Each value is the one Tailwind's default theme gives, so Console and Cellar look the same with this version as before
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- New sources in `tokens/`, one per Tailwind namespace, values from Tailwind 4's default theme, sizes in px:
  - `spacing.json`: `spacing.base` 4px → `--spacing`; steps 1, 1.5, 2, 3, 4, 5, 6, 8, 10 (4–40px) → `--spacing-<n>`, 1.5 as `--spacing-1\.5`, Tailwind's own name for it.
  - `text.json`: xs, sm, base, lg, xl, 2xl, 3xl (12–30px) → `--text-<size>`, each with `--text-<size>--line-height` in Tailwind's ratio form (`calc(1 / 0.75)`).
  - `font-weight.json` (`fontWeight.semibold` 600), `leading.json` (`leading.relaxed` 1.625), `tracking.json` (`tracking.tight` -0.025em), `container.json` (`container.3xl` 768px).
  - `breakpoint.json`: `breakpoint.md` 768px → `--breakpoint-md` on `:root`, and `@custom-media --breakpoint-md (min-width: 768px)`.
- `build.ts`: `"media": true` in the token's CSS extension writes a `@custom-media`; group names in camelCase (`fontWeight`); keys that aren't identifiers quoted in the `.d.ts` (`"1.5"`, `"3xl"`).
- `docs/README.md`: the tokens table, the TypeScript exports, the CSS name extension.
- Release label `minor`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: groups follow Tailwind's namespaces; line heights, tracking and leading keep Tailwind's exact forms (ratio, em, unitless); the breakpoint is both a `:root` variable and a custom media query.
- Style Dictionary warned that token names collided (`base`, `3xl`): its default name is the last segment of the path. Our formats don't use it, but the platform now takes `name/kebab` so names are unique and the warning is gone.
- The line-height ratios and `tracking.tight` (em) have no `$type`: the W3C `number` and `dimension` types don't allow a `calc()` string or em. Nothing reads `$type` yet; the build output is the same either way.
- A token's CSS extension takes `"media": true` to also be declared as `@custom-media <name> (min-width: <value>)`.
- Values in the TypeScript module are all strings, numbers included (`"600"`, `"1.625"`), as the `.d.ts` declares and the README says.
- Tailwind 4.3.5 resolves `px-1.5` to `var(--spacing-1\.5)` when that variable is in the theme (checked by compiling it), so that is the CSS name.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-tokens/pull/5
<!-- SECTION:FINAL_SUMMARY:END -->
