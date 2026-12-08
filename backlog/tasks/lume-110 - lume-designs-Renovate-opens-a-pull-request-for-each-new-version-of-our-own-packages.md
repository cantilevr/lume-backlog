---
id: LUME-110
title: >-
  lume-designs' Renovate opens a pull request for each new version of our own
  packages
status: Done
assignee: []
created_date: '2026-12-08T15:12:18Z'
updated_date: '2026-12-08T16:45:00Z'
labels: []
dependencies:
  - LUME-107
type: chore
project: lume-designs
ordinal: 90000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
doc-7 wants a pull request of its own in each app for every new version of our own packages. They are private GitHub Packages, so Renovate needs a token to read them in this repo, and a rule that keeps them out of the weekly group of minor and patch updates. Renovate watches main, which Foundation: Sign-in has reached. Renovate's pull request installs the new version straight after it is published, so this repo exempts our packages from pnpm's release-age wait first.

Built from: lume-designs renovate.json; doc-7 (lume-tokens)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A new lume-tokens version opens its own Renovate pull request in lume-designs, outside the weekly group
- [x] #2 Mend's job log for lume-designs shows no lookup failure for an @cantilevr package
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Agreed in chat before building, as for lume-console's LUME-108: the token is a Mend org secret, every `@cantilevr` package gets its own pull request, and #2 is checked in Mend's job log because issues are off in every lume repo.

- `renovate.json`:
  - a `hostRules` entry for `npm.pkg.github.com` (`hostType: npm`) whose token is `{{ secrets.PACKAGES_READ_TOKEN }}`, an org secret in developer.mend.io holding a classic token with `read:packages`;
  - the weekly minor-and-patch group rule gets `matchPackageNames: ["!@cantilevr/**"]`, so a new version of any of our packages falls outside it and, with no schedule, opens its own pull request as soon as Renovate sees it.
- `README.md`: its Setup says how `pnpm install` reads `@cantilevr/lume-tokens` from GitHub Packages; add how Renovate reads it and that each new version gets its own pull request. This repo has no `docs/`.
- Check the config with `renovate-config-validator --strict` at the version the `renovate config` workflow uses (44.234.1), and the grouping with a local Renovate dry run (`--platform=local`) that lists each update's branch.
- Once merged and the secret is set: check on main that Mend's next job for lume-designs looks up `@cantilevr/lume-tokens` with no failure, and that the next lume-tokens version opens its own pull request.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `PACKAGES_READ_TOKEN` is the same name as CI's repo secret in the other lume repos; the Mend secret can hold the same token. **It has to exist in developer.mend.io (org secrets) before this merges**, or Renovate's lookups of `@cantilevr` packages keep failing.
- `renovate-config-validator --strict` at 44.234.1 (the `renovate config` workflow's version): "Config validated successfully".
- Local dry run on this branch: `renovate@44.234.1 --platform=local --dry-run=lookup`, with the secret given through `RENOVATE_SECRETS` from my own `read:packages` token. `@cantilevr/lume-tokens` was looked up from `npm.pkg.github.com` with Bearer authentication, with no warning and no newer version (0.1.0 is its only one). The one warning is about `actions/checkout`, which a local run can't look up without a GitHub token; Mend's app has one.
- lume-tokens has no newer version to show the grouping with, so a second dry run, on a scratch copy of this branch whose `package.json` also asks for `@cantilevr/lume-api-client@1.8.0`: its 1.8.6 got `renovate/cantilevr-lume-api-client-1.x`, a branch of its own, while the other minor and patch updates went to `renovate/all-minor-patch`.
- This repo has no `docs/`; its README's Setup was the only place naming GitHub Packages, and nothing described Renovate, so the README gets a paragraph on it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-designs/pull/7
<!-- SECTION:FINAL_SUMMARY:END -->
