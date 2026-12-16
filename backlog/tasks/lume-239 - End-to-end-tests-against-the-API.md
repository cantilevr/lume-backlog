---
id: LUME-239
title: End-to-end tests against the API
status: Done
assignee: []
created_date: '2026-12-15T00:44:51Z'
updated_date: '2026-12-16T12:13:00Z'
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
- [x] #1 An end-to-end test: a seller with Cellar on, an address, a published wine and a draft has a catalogue showing the published wine and not the draft
- [x] #2 CI's `e2e` runs it against the API on every pull request
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From LUME-239, lume-cellar `docs/patterns/testing.md` (End to end; the stub, until the tests run against the API's image; builders and seeding as Console's), `docs/conventions.md` (CI and versions), the README, and Console's `e2e/` (its compose, `api-version.sh`, `support/`), with lume-api's `docs/configuration.md`, `identity/security.md`, `identity/use-cases/sign-in.md`, `account/use-cases/claim-address.md`, `change-account-details.md`, `cellar/use-cases/add-wine.md` and `publish-wine.md`.

- **The API, as Console's:**
  - `e2e/compose.yaml` (project `lume-cellar-e2e`) runs Postgres, Mailpit and the API's latest image, picked by `e2e/api-version.sh` from GHCR.
  - `pnpm e2e:up` and `pnpm e2e:down` start and stop it, reading `PACKAGES_READ_TOKEN` from the environment or `.env.local`.
- **No stub:** `e2e/api-stub.ts` goes. Playwright's `LUME_API_URL` is the API's. An address nobody has claimed is already a 404 `cellar.seller.not_found`, so the not-found tests stay as they are.
- **Seeding, in `e2e/support/`, as Console's.** The `seller` fixture:
  - invites an owner with Cellar on using `lume invite` (`@cantilevr/lume-cli` 2.0.2, a dev dependency) and the admin key;
  - reads the sign-in token from Mailpit and opens a session with `POST /identity/sessions`;
  - then calls the API as Console does, with the session as `Authorization: Bearer`: it claims the address `e2e-` plus a random suffix, sets WhatsApp, and adds and publishes wines, with a builder for a complete wine.
- **Tests:**
  - `catalogue.spec.ts`: published wine shown, draft not (#1).
  - The `axe` check now runs on a seeded seller in the catalogue's main state.
- **CI:** the `e2e` job logs in to GHCR, runs `pnpm e2e:up`, builds, runs Playwright, and prints the containers' logs when a step fails (#2).
- **Docs:** `patterns/testing.md`, `conventions.md` (CI and versions), README.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- **The API from Node:** with no Console proxy here, the fixture signs in directly. `POST /identity/sessions` answers `Set-Cookie: lume_session=…`, and the API accepts the same token as `Authorization: Bearer` (identity `security.md`). Requests without an `Origin` aren't subject to CORS.
- **Compose, from Console's, with changes:**
  - **Its own project, `lume-cellar-e2e`:** a shared `lume-e2e` would have let this repo's `e2e:up` reconfigure Console's running API, and `e2e:down` tear its stack down. A clash now fails on the ports instead.
  - **No file storage:** RustFS, its TLS and bucket setup are dropped. The API only builds S3 clients from its settings and reaches storage only when a file is uploaded or read, which no test here does. CI confirms it reaches Healthy without storage.
  - **Placeholder Console origin:** `LUME_WEB_SIGNINURL` and `LUME_WEB_ALLOWEDORIGIN` point at `https://console.lume.test`, since no browser calls the API here and the sign-in link is read only for its token.
- **WhatsApp:** `lume invite` gives the seller no WhatsApp, so the fixture sets it (`PATCH /accounts/{id}`). The axe check then runs on the catalogue's main state, as `testing.md` asks, with "Contactar por WhatsApp" on the page.
- **The API version:** the latest tag in GHCR, as Console's.
- **lume-api's own doc:** `docs/configuration.md`'s last paragraph describes the end-to-end tests' settings, which are Console's stack (RustFS, Console's origin), not lume-cellar's. That's lume-api's doc, outside this repo.
- **Review:** a reviewer with a fresh context checked the PR. It raised five points: the axe check had lost the main state, the compose project name was shared with Console, the file storage was unneeded, the CI-logs wording was wrong, and some small `seed.ts` items. All five are fixed, re-reviewed and settled, as are its last small leftovers.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cellar/pull/12
<!-- SECTION:FINAL_SUMMARY:END -->
