---
id: LUME-108
title: >-
  lume-console's Renovate opens a pull request for each new version of our own
  packages
status: Done
assignee: []
created_date: '2026-11-27T00:40:00Z'
updated_date: '2026-12-08T16:45:00Z'
labels:
  - console
dependencies:
  - LUME-105
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
doc-7 wants a pull request of its own in each app for every new version of our own packages. They are private GitHub Packages, so Renovate needs a token to read them in this repo, and a rule that keeps them out of the weekly group of minor and patch updates. Renovate watches main, which Foundation: Sign-in has reached. Renovate's pull request installs the new version straight after it is published, so this repo exempts our packages from pnpm's release-age wait first.

Built from: lume-console renovate.json; doc-7 (lume-tokens and lume-api-client)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A new lume-api-client or lume-tokens version opens its own Renovate pull request in lume-console, outside the weekly group
- [x] #2 Mend's job log for lume-console shows no lookup failure for an @cantilevr package
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Agreed in chat before building: the token is a Mend org secret, every `@cantilevr` package gets its own pull request, and #2 is checked in Mend's job log because issues are off here.

- `renovate.json`:
  - a `hostRules` entry for `npm.pkg.github.com` (`hostType: npm`) whose token is `{{ secrets.PACKAGES_READ_TOKEN }}`, an org secret in developer.mend.io holding a classic token with `read:packages`, like CI's `PACKAGES_READ_TOKEN`;
  - the weekly minor-and-patch group rule gets `matchPackageNames: ["!@cantilevr/**"]`, so a new version of any of our packages falls outside it and, with no schedule, opens its own pull request as soon as Renovate sees it.
- `docs/conventions.md`: a Renovate section saying both.
- Check the config with `renovate-config-validator --strict`, and the grouping with a local Renovate dry run (`--platform=local`) that lists each update's branch.
- Once merged and the secret is set: check on main that Mend's next job for lume-console looks up every `@cantilevr` package, and that the next lume-api-client or lume-tokens version opens its own pull request.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `config:recommended` (Renovate 45) has no release-age wait of its own; only pnpm's applies, which LUME-105 exempts our packages from.
- `PACKAGES_READ_TOKEN` is the same name as CI's repo secret; the Mend secret can hold the same token. **It has to exist in developer.mend.io (org secrets) before this merges**, or Renovate's lookups of `@cantilevr` keep failing.
- Local dry run on this branch: `renovate@45.3.0 --platform=local --dry-run=lookup`, with the secret given through `RENOVATE_SECRETS` from my own `read:packages` token. No warnings. `@cantilevr/lume-api-client` 1.8.0 → 1.8.6 got `renovate/cantilevr-lume-api-client-1.x` and `@cantilevr/lume-cli` 0.2.0 → 0.4.0 got `renovate/cantilevr-lume-cli-0.x`, each its own branch; 27 other updates went to `renovate/all-minor-patch`. `@cantilevr/lume-tokens` was looked up with no newer version.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/26
<!-- SECTION:FINAL_SUMMARY:END -->
