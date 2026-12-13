---
id: LUME-193
title: 'Console: PACKAGES_READ_TOKEN from an untracked .env.local'
status: Done
assignee: []
created_date: '2026-12-12T17:42:21Z'
updated_date: '2026-12-13T18:19:00Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`pnpm e2e:up` needs `PACKAGES_READ_TOKEN` in the environment: `e2e/api-version.sh` reads it to find lume-api's latest image on GHCR. Today a developer exports it by hand in each shell. The user wants it kept in a local file instead.

Decided with the user (2026-12-13):
- `.env` stays committed, with `VITE_API_URL=/api` only, so CI (`check.yml`, which builds with it) doesn't change. The token goes in `.env.local`, which `.gitignore` already ignores (`*.local`). Vite loads `.env.local` too, but only `VITE_` variables reach the bundle, so the token never does. A committed `.env.local.example` lists it, empty.
- `e2e:up` loads `.env.local` when there is one, before running `api-version.sh` (for example `set -a; . ./.env.local; set +a`). A token already exported, as in CI, still works.
- `docker login ghcr.io` and `pnpm install` (the developer's own `~/.npmrc`) are one-time setups that persist, and stay as they are.

Type: chore, no change in behaviour.

Docs to update in lume-console: README (Setup), `docs/conventions.md` (Locally), `docs/patterns/testing.md` (how the token is given locally).

Built from: lume-console `package.json` (`e2e:up`), `e2e/api-version.sh`, `.env`, `.gitignore`, README (Setup)

Integration branch: chore/console-upkeep
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 With .env.local copied from .env.local.example and the token filled in, pnpm e2e:up starts the services with no PACKAGES_READ_TOKEN exported in the shell
- [x] #2 With the token exported and no .env.local, pnpm e2e:up works as before
- [x] #3 Git ignores .env.local, and the committed .env.local.example lists an empty PACKAGES_READ_TOKEN
- [x] #4 The README's Setup tells a new developer to copy .env.local.example to .env.local and fill in the token
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add a committed `.env.local.example` with an empty `PACKAGES_READ_TOKEN=`. `.gitignore`'s `*.local` already ignores `.env.local`, and does not match the example.
- `e2e:up` sources `.env.local`, when there is one, with `set -a; . ./.env.local; set +a`, before running `e2e/api-version.sh`. With no `.env.local` nothing changes, so an exported token (CI) still works.
- `.env` stays as it is (`VITE_API_URL=/api`); Vite loads `.env.local` too but only exposes `VITE_` variables, so the token never reaches the bundle.
- Docs: README (Setup), `docs/conventions.md` (Locally), `docs/patterns/testing.md` (how the token is given locally).
- Check #1 and #2 by hand, running `pnpm e2e:up` both ways.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- An exported token wins over `.env.local`: `e2e:up` loads the file only when `PACKAGES_READ_TOKEN` is empty or unset. Otherwise copying the example without filling it in, or leaving a stale token there, would silently override an exported one, breaking "a token already exported still works" (found in review).
- `api-version.sh`'s message for a missing token now names both places: "in .env.local or exported".
- Review: settled, no open points.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/59
<!-- SECTION:FINAL_SUMMARY:END -->
