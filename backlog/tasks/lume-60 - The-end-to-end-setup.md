---
id: LUME-60
title: The end-to-end setup
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T00:53:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-59
type: chore
project: lume-console
ordinal: 60000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/testing.md; lume-api docs/configuration.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `e2e/compose.yaml` runs, with MinIO's `lume-files` bucket and its CORS rule for the test's address, lume-api's image at the highest version tag in GHCR with Postgres, MinIO and Mailpit, with `e2e/postgres-init.sql` and the settings in patterns/testing.md (the SMTP sender, `lume.web.sign-in-url` at the test's Console address, MinIO, the test admin key, `lume.web.allowed-origin` at the test's address, no cookie domain), locally and in CI
- [x] #2 A test seeds an owner with lume-cli's invite against it and reads the link from Mailpit
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `e2e/compose.yaml` runs these services:
  - `files`: RustFS, pinned. MinIO's images can't be pulled, so RustFS stands in for it, as agreed. It publishes ports 8080 (the API's) and 9000 to the host.
  - `api`: `ghcr.io/cantilevr/lume-api:${LUME_API_VERSION}`. It runs in RustFS's network namespace (`network_mode: service:files`), so `http://localhost:9000` reaches storage from both the API and the browser. The presigned upload URLs work from Playwright that way.
  - `files-setup`: a one-shot `amazon/aws-cli` that creates `lume-files`, sets a CORS rule allowing `http://localhost:4173` (PUT, GET), and sets a public-read policy on objects. The API waits for it to finish.
  - `postgres`: 18-alpine with `e2e/postgres-init.sql`, which creates `lume`, `lume_owner` and `lume_app`, and grants `lume_owner` `CREATE`, as production's grant Job does.
  - `mailpit`: catches the API's SMTP mail.
- The API's settings follow patterns/testing.md and lume-api's configuration.md:
  - the `smtp` sender, pointed at Mailpit
  - `lume.web.sign-in-url` = `http://localhost:4173/sign-in`
  - `lume.web.allowed-origin` = `http://localhost:4173`, with no cookie domain
  - the files settings pointed at RustFS
  - `lume.admin.api-key-hash` = the SHA-256 of a fixed test key
- `e2e/api-version.sh` lists lume-api's tags in GHCR and prints the highest version. It exits 1 with a clear message if GHCR refuses the token or no version tag exists.
- `pnpm e2e:up` / `pnpm e2e:down` wrap `docker compose up -d --wait` / `down -v`.
- CI's `e2e` job logs in to GHCR with `PACKAGES_READ_TOKEN`, runs `e2e:up`, then `pnpm e2e`.
- `@cantilevr/lume-cli` becomes a pinned devDependency. `e2e/support/` holds the helpers:
  - `seed.ts` runs `lume invite --json` with `LUME_API_URL` and the test key.
  - `mailpit.ts` polls Mailpit's API for an address's email and returns its sign-in link.
- A spec seeds a new owner with a fresh email and checks that the link from Mailpit points at the test's sign-in page.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- MinIO's images can't be pulled (Docker Hub says the repo doesn't exist; quay.io answers 401), so RustFS 1.0.7 stands in for it, as agreed. Checked by hand that it enforces the bucket's CORS rule: a preflight from `http://localhost:4173` gets `Access-Control-Allow-Origin`, and one from any other origin gets 403. It also serves public reads under a bucket policy.
- lume-api publishes only version and commit-SHA tags, with no `latest`. `e2e/api-version.sh` reads GHCR's tag list and keeps the highest `x.y.z`.
- The API runs in RustFS's network namespace, not the other way around. That lets the API wait on `files-setup` completing, and lets `docker compose up --wait` hold until the API is ready. The API's image has no curl, so its healthcheck reads `/actuator/health/readiness` over bash's `/dev/tcp`.
- The sign-in link has the form `<sign-in-url>#token=…`; `e2e/support/mailpit.ts` takes it from the email's text.
- Adding `@cantilevr/lume-cli` made pnpm add it and the admin client to `minimumReleaseAgeExclude`, as it had for the API client.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/7
<!-- SECTION:FINAL_SUMMARY:END -->
