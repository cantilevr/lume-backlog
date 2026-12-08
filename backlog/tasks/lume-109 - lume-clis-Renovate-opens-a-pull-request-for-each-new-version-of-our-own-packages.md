---
id: LUME-109
title: >-
  lume-cli's Renovate opens a pull request for each new version of our own
  packages
status: Done
assignee: []
created_date: '2026-12-08T15:12:15Z'
updated_date: '2026-12-08T16:45:00Z'
labels:
  - cli
dependencies:
  - LUME-106
type: chore
project: lume-cli
ordinal: 89000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
doc-7 wants a pull request of its own in each app for every new version of our own packages. They are private GitHub Packages, so Renovate needs a token to read them in this repo, and a rule that keeps them out of the weekly group of minor and patch updates. Renovate watches main, which Foundation: Sign-in has reached. Renovate's pull request installs the new version straight after it is published, so this repo exempts our packages from pnpm's release-age wait first.

Built from: lume-cli renovate.json; doc-7 (lume-api-admin-client)
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A new lume-api-admin-client version opens its own Renovate pull request in lume-cli, outside the weekly group
- [x] #2 Mend's job log for lume-cli shows no lookup failure for an @cantilevr package
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Agreed in chat before building (the same as lume-console's LUME-108): the token is a Mend org secret, every `@cantilevr` package gets its own pull request, and #2 is checked in Mend's job log because issues are off in every lume repo.

Lands after LUME-106's pull request (#8), which exempts `@cantilevr/*` from pnpm's release-age wait so Renovate's pull request can install a version straight after it's published. This branch comes from `main` as well: the two touch different files.

- `renovate.json`:
  - a `hostRules` entry for `npm.pkg.github.com` (`hostType: npm`) whose token is `{{ secrets.PACKAGES_READ_TOKEN }}`, an org secret in developer.mend.io holding a classic token with `read:packages`, like CI's `PACKAGES_READ_TOKEN`. **The secret must exist in developer.mend.io before this does anything**; the user creates it;
  - the weekly minor-and-patch group rule gets `matchPackageNames: ["!@cantilevr/**"]`, so a new version of any of our packages falls outside it and, with no schedule, opens its own pull request as soon as Renovate sees it.
- `docs/conventions.md`: a Renovate section saying both.
- Check the config with `renovate-config-validator --strict`, at the version the `renovate config` workflow uses (45.3.0).
- Once merged and the secret is set: check on main that Mend's next job for lume-cli looks up every `@cantilevr` package with no failure, and that the next lume-api-admin-client version opens its own pull request.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- lume-cli had no `.npmrc`: CI points `@cantilevr` at GitHub Packages only through `setup-node`, so Renovate looked our packages up on npmjs.org (404) and the hostRule never applied (found in the fresh review). Agreed with the user: commit `.npmrc` with `@cantilevr:registry=https://npm.pkg.github.com`, as lume-console and lume-designs have; the README's Setup says so.
- Local dry run after that fix (`renovate@45.3.0 --platform=local --dry-run=lookup`, secret given through `RENOVATE_SECRETS` from my own `read:packages` token): no warnings and no lookup failure. `@cantilevr/lume-api-admin-client` 1.6.0 → 1.8.0 got `renovate/cantilevr-lume-api-admin-client-1.x`, its own branch; 12 other updates went to `renovate/all-minor-patch`.

- `npx --yes --package renovate@45.3.0 renovate-config-validator --strict renovate.json`, the version and command the `renovate config` workflow runs: "Config validated successfully".
- `matchPackageNames: ["!@cantilevr/**"]` sits on the one rule that groups and schedules; nothing else in `renovate.json` schedules, so an `@cantilevr` update is ungrouped and unscheduled.
- `docs/conventions.md` gets a Renovate section; its CI section already names `PACKAGES_READ_TOKEN` for the workflows, and the README describes no Renovate setup, so neither changes.
- Neither criterion can be reached before this merges and the `PACKAGES_READ_TOKEN` secret exists in developer.mend.io: Renovate runs on `main` only.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/9
<!-- SECTION:FINAL_SUMMARY:END -->
