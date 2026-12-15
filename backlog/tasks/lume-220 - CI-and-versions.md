---
id: LUME-220
title: CI and versions
status: Done
assignee: []
created_date: '2026-12-15T00:43:55Z'
updated_date: '2026-12-15T14:58:00Z'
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
- [x] #1 Every pull request runs format, lint, types, the tests and the build; Renovate opens its weekly group
- [x] #2 Its checks are required by lume-site's ruleset (by you)
- [x] #3 Every pull request shows its computed version; a merge into the integration branch tags 0.1.0, then a patch; a rebuild run by hand (`release.yml`) releases the branch's head; a push to main never releases
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From lume-site `docs/conventions.md` (CI, Renovate, Versions, Locally), `patterns/testing.md` and doc-6 (Versions, Rebuilds), following lume-console's workflows:

- Tests: Vitest (`pnpm test`, `vitest run --passWithNoTests` until LUME-227 brings the redirect and its test); Playwright against `wrangler pages dev` over the build (`pnpm preview`), in Chromium and WebKit, with the first tests: `/pt/` and `/en/` open in their language. axe comes with LUME-227, whose AC #3 owns it.
- `check.yml`: a `check` job (format, lint, `astro check`, Vitest, build) and an `e2e` job (build, then Playwright), installing `@cantilevr` packages with `PACKAGES_READ_TOKEN`. commitlint stays in `commitlint.yml`.
- `renovate.json` as Console's (weekly group, a pull request per `@cantilevr` version, the workflows' and hooks' pinned `--package` versions), and `renovate-config.yml` validating it.
- `scripts/version.sh`, `scripts/rebuild-target.sh` (what a rebuild releases, and its refusals), `version.yml` (comments the computed version on a pull request into an integration branch) and `release.yml` (tags a merge into an integration branch `v<version>`, 0.1.0 then a patch; run by hand on an integration branch, releases its head; never on `main`), as Console's.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Vitest runs with `--passWithNoTests` until LUME-227 adds the redirect's test (agreed with the user).
- No axe check yet: LUME-218's placeholder pages have no `<h1>` (axe's `page-has-heading-one`), and LUME-227's AC #3 owns axe (agreed with the user).
- commitlint stays in its own `commitlint.yml`, which re-runs on title edits; conventions.md's CI section said it ran in `check.yml` and now says so (agreed with the user).
- Playwright waits for `/pt/`, not `/`: `/` answers 404 until LUME-227's redirect.
- pnpm fails the install on unapproved install scripts; esbuild's and workerd's are denied (`allowBuilds` in `pnpm-workspace.yaml`), and wrangler runs without them.
- `check.yml` and `renovate-config.yml` run on pull requests only, not on a push to `main` as Console's do: conventions name pull requests, and nothing runs on `main`.
- Not added: `.env.local.example`. Conventions' Locally names it, but nothing in lume-site reads `.env.local`; the README has the token in `~/.npmrc`. That disagreement predates this task.
- The rebuild's target (refusing a branch that isn't an integration branch, a missing one, or an already-released head) is `scripts/rebuild-target.sh` rather than Console's inline shell, at the user's request; it reads `origin` through the job's checkout instead of a token URL. A refusal's reason is in the Target step's log, not an `::error::` annotation.
- For LUME-227: `wrangler pages dev` warns no `compatibility_date` is set; once `functions/index.ts` lands, pin it in `pnpm preview` to the Pages project's date.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-site/pull/3
<!-- SECTION:FINAL_SUMMARY:END -->
