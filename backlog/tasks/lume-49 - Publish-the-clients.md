---
id: LUME-49
title: Publish the clients
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T03:00:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-48
type: chore
project: lume-api
ordinal: 49000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: doc-6 Versions, First versions
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A merge publishes each client to GitHub Packages at its first version, and later only when a major or minor bump changes its part of the spec
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Each merge into the integration branch publishes `@cantilevr/lume-api-client` and `@cantilevr/lume-api-admin-client` to GitHub Packages, at lume-api's version, when the client needs it.

A client is published when any of these holds:
- GitHub Packages has no version of it yet (its first version, whatever the bump).
- Its own spec file changed since the last release (oasdiff reports any change): `openapi.json` for the api client, `openapi-admin.json` for the admin client.
- Its code changed since the last release tag: its package, the mutator, `scripts/extras.ts`, the Orval or build config, or the lockfile. Agreed with the user as a departure from doc-6, so a mutator fix ships at the patch version.

Its version is always lume-api's version at that merge.

1. `scripts/version.sh` also prints `changed=<spec files that changed>`, which the `version` action passes on.
2. `scripts/clients.sh <latest tag> <changed specs> <published clients>` prints `clients=<the client directories to publish>`, following the rules above.
3. Packaging: each client is bundled with tsdown into `dist/` (`index.js`, `index.d.ts`), with the private mutator inlined. `uuid` becomes each client's dependency; `zod` and `@tanstack/react-query` stay peers. Each client gets `files: ["dist"]`, `exports` pointing at `dist`, `publishConfig` for `npm.pkg.github.com`, and `repository` pointing at lume-api.
4. `release.yml` gets a `publish` step: it asks GitHub Packages which clients already exist, runs `clients.sh`, builds, sets each chosen client's version to lume-api's, and publishes it with `pnpm publish`.
5. `version.yml`'s PR comment also says which clients the merge publishes.
6. The `clients` CI job builds the packages and runs a `pnpm pack` dry run, so the packaging is checked on every PR.
7. No test ships for the release scripts. They're checked by hand with a throwaway harness (a stub `oasdiff` and a temporary git repo), and that check is described below.
8. Docs: `docs/modules/platform/web/openapi.md` gets a "Publishing" part.
<!-- SECTION:PLAN:END -->
