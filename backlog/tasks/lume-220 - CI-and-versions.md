---
id: LUME-220
title: CI and versions
status: In Progress
assignee: []
created_date: '2026-12-15T00:43:55Z'
updated_date: '2026-12-15T14:31:00Z'
labels:
  - site
milestone: m-3
dependencies:
  - LUME-218
type: chore
project: lume-site
ordinal: 178000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Shared catalogue, The legal texts are published.

Built from lume-site `docs/conventions.md` (CI, Versions), `patterns/testing.md` (Vitest; Playwright and axe against `wrangler pages dev`), doc-6 (Versions, Rebuilds).

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Every pull request runs format, lint, types, the tests and the build; Renovate opens its weekly group
- [ ] #2 Its checks are required by lume-site's ruleset (by you)
- [ ] #3 Every pull request shows its computed version; a merge into the integration branch tags 0.1.0, then a patch; a rebuild run by hand (`release.yml`) releases the branch's head; a push to main never releases
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From lume-site `docs/conventions.md` (CI, Renovate, Versions, Locally), `patterns/testing.md` and doc-6 (Versions, Rebuilds), following lume-console's workflows:

- Tests: Vitest (`pnpm test`, `vitest run --passWithNoTests` until LUME-227 brings the redirect and its test); Playwright with `@axe-core/playwright` against `wrangler pages dev` over the build (`pnpm preview`), in Chromium and WebKit, with the first tests: `/pt/` and `/en/` open, and no `axe` violations on either.
- `check.yml`: a `check` job (format, lint, `astro check`, Vitest, build) and an `e2e` job (build, then Playwright), installing `@cantilevr` packages with `PACKAGES_READ_TOKEN`. commitlint stays in `commitlint.yml`.
- `renovate.json` as Console's (weekly group, a pull request per `@cantilevr` version, the workflows' and hooks' pinned `--package` versions), and `renovate-config.yml` validating it.
- `scripts/version.sh`, `version.yml` (comments the computed version on a pull request into an integration branch) and `release.yml` (tags a merge into an integration branch `v<version>`, 0.1.0 then a patch; run by hand on an integration branch, releases its head; never on `main`), as Console's.
- `.env.local.example` with `PACKAGES_READ_TOKEN`, as Conventions' Locally names.

The required checks in lume-site's ruleset (#2) are set by the user.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Vitest runs with `--passWithNoTests` until LUME-227 adds the redirect's test (agreed with the user).
<!-- SECTION:NOTES:END -->
