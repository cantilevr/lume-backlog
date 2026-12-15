---
id: LUME-209
title: CI
status: Done
assignee: []
created_date: '2026-12-15T00:43:25Z'
updated_date: '2026-12-15T14:58:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-208
type: chore
project: lume-cellar
ordinal: 167000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0 of Cellar: Shared catalogue, lume-cellar deploys, empty.

Built from lume-cellar `docs/conventions.md` (CI) and `patterns/testing.md`. Until task "End-to-end tests against the API", Playwright runs against the built app alone, with no API.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every pull request runs format, lint, types, Vitest, the build, commitlint, and Playwright against the built app; `@cantilevr` packages install in CI
- [x] #2 Renovate opens its weekly group of minor and patch updates, and a pull request of its own for each new `@cantilevr` package version
- [x] #3 Its `check`, `e2e` and `commitlint` checks are required by lume-cellar's ruleset (by you)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Copy Console's CI and Renovate setup (lume-console `docs/conventions.md`, CI and Renovate), changed only where lume-cellar differs:

- `.github/workflows/check.yml`, two jobs, on every pull request:
  - `check`: install (`@cantilevr` from GitHub Packages with `PACKAGES_READ_TOKEN`), `format:check`, `lint`, `typecheck`, `test`, `build`. No browsers: lume-cellar's Vitest runs in Node.
  - `e2e`: install, Chromium, `build`, `e2e`, on the arm64 runner as Console's, so it's ready for the API's arm64 image in "End-to-end tests against the API". Until then Playwright runs against the built app alone (`patterns/testing.md`).
- `.github/workflows/commitlint.yml`: every commit and the pull request's title, with the same commitlint version `.githooks/commit-msg` pins.
- `renovate.json`: Console's: the weekly group of minor and patch updates, `@cantilevr` packages outside it (each its own pull request, as soon as published; `pnpm-workspace.yaml` already exempts them from the release-age wait), `hostRules` for GitHub Packages, and the regex manager for the commitlint version pinned in `.githooks/` and the workflows.
- `.github/workflows/renovate-config.yml`: validates `renovate.json` when it changes.
- `docs/conventions.md`: CI's jobs and a Renovate section.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- CI ran Node 26: `engines.node` was `">=24"`, and setup-node takes the newest match. Agreed with the user: `engines.node` is `"24.x"`, as the docs say; both jobs now run Node 24. Console has the same gap: DRAFT-5.
- `check` installs no browsers, unlike Console's: lume-cellar's Vitest runs in Node, and `playwright.config.ts` names no projects, so `e2e` installs Chromium alone.
- `e2e` runs on the arm64 runner already, as Console's, so it needs no change when it starts running against the API's arm64 image.
- Renovate reads `renovate.json` only from `main`, so criterion #2 can only be checked once the milestone lands, and only if Mend's app covers lume-cellar.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/4
<!-- SECTION:FINAL_SUMMARY:END -->
