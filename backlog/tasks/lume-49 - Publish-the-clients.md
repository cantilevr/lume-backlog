---
id: LUME-49
title: Publish the clients
status: In Review
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T03:21:00Z'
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- tsdown is pinned at 0.23.7: 0.23.8 came out on 2026-12-02 and fails pnpm's minimum release age. pnpm offered to exempt it in `pnpm-workspace.yaml`; I didn't take that.
- Bundling the declarations failed until tsdown ran tsc eagerly (`dts.tsc.eager`). The mutator's `Issue` type had to be exported, because `codeOf`'s declared type names it.
- Each client inlines its own copy of the mutator, so `configure()` on one client doesn't change the other. No app uses both.
- The public spec has no operations yet, so `@cantilevr/lume-api-client` holds the types, the Zod schemas, the extras, `configure` and `LumeApiError`, but no calls or hooks. Its `dist/index.js` imports `uuid` only for its side effects until the first public operation uses the mutator.
- "Its code changed" is a `git diff` against the latest release's tag, over the client's `src/` and `package.json`, the mutator, `scripts/extras.ts`, the Orval and tsdown config, `clients/package.json` and the lockfile. So a dev-dependency bump (vitest, prettier) also publishes both clients at the patch version. That's cheap and keeps the rule simple.
- A client counts as published when `GET /orgs/cantilevr/packages/npm/<name>` answers, with the workflow's token (`packages: read` in `version.yml`, `write` in `release.yml`).
- The published `package.json` keeps the mutator under `devDependencies` (as `0.0.0`). Consumers never install dev dependencies.
- pnpm 12 lists tsdown as "awaiting approval" because it ships a `skills/` folder. It's left unapproved: nothing in it runs, and the build doesn't need it.
- Checked by hand, outside the PR, with a stub `oasdiff` and a temporary git repo:
  - `version.sh`'s `changed=` for: first release (both), nothing changed (none), a public minor (`openapi.json`), an admin breaking change (`openapi-admin.json`), both, and a spec missing from the release (that one).
  - `clients.sh` for: never published (both), only one published (the other), nothing changed (none), no earlier tag (both), each spec changed (its client), tests and README only (none), admin code changed (admin), mutator changed (both).
  - Both also run under macOS's bash 3.2.
- Both packed tarballs, installed in a scratch consumer with zod and react-query, type-check under `strict` without `skipLibCheck`. Calling `inviteOwner` against a closed port throws `LumeApiError` `client.api.unreachable`.
<!-- SECTION:NOTES:END -->
