---
id: LUME-239
title: End-to-end tests against the API
status: In Progress
assignee: []
created_date: '2026-12-15T00:44:51Z'
updated_date: '2026-12-16T01:12:00Z'
labels:
  - cellar
milestone: m-3
dependencies:
  - LUME-230
  - LUME-237
  - LUME-238
type: feature
project: lume-cellar
ordinal: 197000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3 of Cellar: Shared catalogue, A seller's catalogue opens.

Built from lume-cellar `patterns/testing.md`. Playwright runs on arm64 runners against the arm64 API image and its database; the seller is seeded through lume-cli's admin client and Console's calls to the API.

This task closes the slice. Check, in production: a claimed address shows its published wines, with "Privacy" opening the policy; a photo's second load is a Cloudflare cache HIT.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An end-to-end test: a seller with Cellar on, an address, a published wine and a draft has a catalogue showing the published wine and not the draft
- [ ] #2 CI's `e2e` runs it against the API on every pull request
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-239, lume-cellar `docs/patterns/testing.md` (End to end; the stub, until the tests run against the API's image; builders and seeding as Console's), `docs/conventions.md` (CI and versions), the README, and Console's `e2e/` (its compose, `api-version.sh`, `support/`), with lume-api's `docs/configuration.md`, `identity/security.md`, `identity/use-cases/sign-in.md`, `account/use-cases/claim-address.md`, `cellar/use-cases/add-wine.md` and `publish-wine.md`.

- **The API, as Console's:** `e2e/compose.yaml` runs Postgres, Mailpit, RustFS and the API's latest image, picked by `e2e/api-version.sh` from GHCR. `pnpm e2e:up` and `pnpm e2e:down` start and stop it, reading `PACKAGES_READ_TOKEN` from the environment or `.env.local`.
- **No stub:** `e2e/api-stub.ts` goes. Playwright's `LUME_API_URL` is the API's. An address nobody has claimed is already a 404 `cellar.seller.not_found`, so the not-found tests stay as they are.
- **Seeding, in `e2e/support/`, as Console's:**
  - `lume invite` (`@cantilevr/lume-cli`, a dev dependency) with the admin key invites an owner with Cellar on.
  - The sign-in link is read from Mailpit, and `POST /identity/sessions` opens a session.
  - With that session, the API is called as Console calls it: `PUT /accounts/{id}/address`, add a wine, publish a wine. Builders give a complete wine.
  - A test's address is `e2e-` plus a random suffix, so tests don't share a seller.
- **Tests:**
  - `catalogue.spec.ts`: a seller with an address, a published wine and a draft has a catalogue that shows the published wine and not the draft (#1).
  - Its `axe` check runs on a seeded seller instead of the stub's `casa-ferreira`.
- **CI:** the `e2e` job logs in to GHCR, runs `pnpm e2e:up`, builds, runs Playwright on every pull request, and prints the containers' logs on failure (#2).
- **Docs:**
  - `patterns/testing.md`: the stub paragraph becomes the compose and the seeding.
  - `conventions.md`: CI and versions.
  - README: `e2e:up` and `e2e:down`, and the token.
<!-- SECTION:PLAN:END -->
