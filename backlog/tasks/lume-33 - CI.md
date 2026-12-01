---
id: LUME-33
title: CI
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T23:20:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-32
  - LUME-4
type: chore
project: lume-console
ordinal: 33000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-console docs/conventions.md CI, patterns/testing.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every PR runs format, lint, types, Vitest, commitlint and the build, and Playwright in Chromium and WebKit against the built app alone, until LUME-60 adds the API
- [x] #2 A PR template with "Plan", "Implementation notes" and "Docs to update"; Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`; task status through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **`check`**, `.github/workflows/check.yml`, on every pull request and on a push to `main`: pnpm and Node from `package.json`, `pnpm install --frozen-lockfile` with `PACKAGES_READ_TOKEN` for `@cantilevr/lume-tokens`, then Chromium for Vitest's `ui` project, the format check, lint, the type check, `pnpm test` and `pnpm build`.
- **`e2e`**, a second job in the same workflow, so it runs alongside `check`: installs Chromium and WebKit with their system dependencies, builds, and runs Playwright against the built app served by `vite preview`. LUME-60 adds Docker Compose and the API to this job.
- **Playwright.** `@playwright/test` at the version of `playwright`; `playwright.config.ts` with the `chromium` and `webkit` projects, `testDir: e2e`, and a `webServer` running `vite preview`; `pnpm e2e`. One test, `e2e/console-opens.spec.ts`: the built app opens at `/` with no page error and no console error (agreed with you), until LUME-60's tests connect the real pieces. Vitest leaves `e2e/` alone.
- **commitlint**: `commitlint.yml` and `commitlint.config.mjs` as lume-tokens and lume-cli have them, checking every commit and the title, and `.githooks/commit-msg` for local commits, in the README's setup.
- **The PR template**, `.github/pull_request_template.md`: "Plan", "Implementation notes", "Acceptance criteria", "Docs to update", as the other repos have it.
- **Renovate**: `renovate.json` with the weekly non-major group, `LUME-0:` commits, and the regex manager for pinned `--package` versions in the workflows and hooks; `renovate-config.yml` runs `renovate-config-validator --strict`.
- **Task status**: `report-task-status.yml` is already on the integration branch (LUME-4's workflow); this pull request is the first whose status it reports.
- **Docs**: the README's setup and scripts; testing.md's end-to-end row and conventions.md's CI section, for the smoke test and where it runs.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `@cantilevr/lume-tokens` installs in CI through `setup-node`'s registry and scope, with `NODE_AUTH_TOKEN` from `PACKAGES_READ_TOKEN`; the repo's `.npmrc` keeps only the registry.
- The `check` job installs Chromium alone, for Vitest's `ui` project; the `e2e` job installs Chromium and WebKit.
- `pnpm e2e` serves `dist/` with `vite preview` on port 4173 and doesn't build, so it's `pnpm build` first, locally and in CI; locally it reuses a preview already running.
- `playwright.config.ts` and `e2e/` are in `tsconfig.node.json`, so the type check and typed lint cover them; Vitest's `include` (`test/**`) already leaves `e2e/` out.
- commitlint, its config, the hook, the PR template and Renovate's config are copied unchanged from lume-tokens and lume-cli.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/2
<!-- SECTION:FINAL_SUMMARY:END -->
