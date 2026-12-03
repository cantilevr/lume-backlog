---
id: LUME-49
title: Publish the clients
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T04:04:00Z'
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
- [x] #1 A merge publishes each client to GitHub Packages at its first version, and later only when a major or minor bump changes its part of the spec
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Each merge into the integration branch publishes `@cantilevr/lume-api-client` and `@cantilevr/lume-api-admin-client` to GitHub Packages, at lume-api's version, when the client needs it. Each client is compared with its own latest published version, not with lume-api's latest release.

A client is published when any of these holds:
- GitHub Packages has no version of it yet (its first version, whatever the bump).
- Its spec file changed since its latest version's release (oasdiff reports any change): `openapi.json` for the api client, `openapi-admin.json` for the admin client.
- Its code changed since its latest version's tag: its package, the mutator, `scripts/extras.ts`, the Orval or tsdown config, `tsconfig.json`, `pnpm-workspace.yaml`, or the lockfile. Agreed with the user as a departure from doc-6, so a mutator fix ships at the patch version.

A client already published at the merge's version is skipped, so a re-run finishes a publish that failed halfway. Its version is always lume-api's version at that merge.

1. `scripts/clients.sh <owner> <next version>`, with `PACKAGES_TOKEN` set, prints `clients=<the client directories to publish>`, following the rules above. It reads each client's versions from GitHub Packages; only a 404 means "none yet", and any other error fails.
2. `.github/actions/clients` installs oasdiff (now its own action, `.github/actions/oasdiff`, shared with `version`) and runs the script.
3. Packaging: each client is bundled with tsdown into `dist/` (`index.js`, `index.d.ts`), with the private mutator inlined. `uuid` becomes each client's dependency; `zod` and `@tanstack/react-query` stay peers. Each client gets `files: ["dist"]`, `exports` pointing at `dist`, `publishConfig` for `npm.pkg.github.com`, and `repository` pointing at lume-api.
4. `release.yml` gets a `clients` job after the release: it picks the clients, builds them, sets each one's version to lume-api's, and publishes each with `pnpm publish`. If one fails it still tries the others, then fails.
5. `version.yml`'s PR comment also says which clients the merge publishes.
6. The `clients` CI job builds the packages and runs a `pnpm pack` dry run, so the packaging is checked on every PR.
7. No test ships for the release scripts. They're checked by hand with a throwaway harness (stub `gh` and `oasdiff`, and a temporary git repo), and that check is described below.
8. Docs: `docs/modules/platform/web/openapi.md` gets a "Publishing" part.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- tsdown is pinned at 0.23.7: 0.23.8 came out on 2026-12-02 and fails pnpm's minimum release age. pnpm offered to exempt it in `pnpm-workspace.yaml`; I didn't take that.
- Bundling the declarations failed until tsdown ran tsc eagerly (`dts.tsc.eager`). The mutator's `Issue` type had to be exported, because `codeOf`'s declared type names it.
- Each client inlines its own copy of the mutator, so `configure()` on one client doesn't change the other. No app uses both.
- The public spec has no operations yet, so `@cantilevr/lume-api-client` holds the types, the Zod schemas, the extras, `configure` and `LumeApiError`, but no calls or hooks. Its `dist/index.js` imports `uuid` only for its side effects until the first public operation uses the mutator.
- "Its code changed" is a `git diff` against the client's latest version's tag. That covers the client's `src/` and `package.json`, the mutator, `scripts/extras.ts`, the Orval and tsdown config, `clients/package.json`, `tsconfig.json`, `pnpm-workspace.yaml` and the lockfile. So a dev-dependency bump (vitest, prettier) also publishes both clients at the patch version. That's cheap and keeps the rule simple.
- Review (a reviewer with a fresh context) found that comparing with lume-api's latest release couldn't recover from a failed publish. A re-run picked an already-published client again, `pnpm publish` failed on it, and the other client was never tried. A run nobody re-ran lost its change for good, since the next merge compared with the new release. So each client is now compared with its own latest version, and `version.sh` is back to how it was.
- The versions come from `GET /orgs/cantilevr/packages/npm/<name>/versions`, read with `PACKAGES_READ_TOKEN` (a classic token with `read:packages`, already used by `.github/actions/emails`). GitHub promises that endpoint only to a classic token. It often answers 404 for a package the token can't see, which `GITHUB_TOKEN` would have turned into "publish both on every merge". The workflow's own token still downloads the release specs (the repo is private) and publishes. `version.yml` no longer asks for `packages: read`.
- The published `package.json` keeps the mutator under `devDependencies` (as `0.0.0`). Consumers never install dev dependencies.
- pnpm 12 lists tsdown as "awaiting approval" because it ships a `skills/` folder. It's left unapproved: nothing in it runs, and the build doesn't need it.
- Checked by hand, outside the PR, with stub `gh` and `oasdiff` and a temporary git repo:
  - never published: both;
  - a re-run with one client already at the version: only the other;
  - a re-run with both at it: none;
  - nothing changed: none;
  - a 403 on the lookup: the job fails;
  - tests only: none;
  - the public spec changed: the api client;
  - a missed admin publish: caught up at the next merge, then nothing;
  - `tsconfig.json` changed: both;
  - a latest version with no tag: the job fails;
  - 0.10.0 is taken as later than 0.9.0.
  - It also runs under macOS's bash 3.2.
- The first CI run on the real API caught a bug the stub missed: on a 404, `gh api` also prints the error's JSON to stdout, and the script read it as a version. Its output is now kept only when the call succeeds. Run locally against the real API, both clients come out as never published.
- Both packed tarballs, installed in a scratch consumer with zod and react-query, type-check under `strict` without `skipLibCheck`. Calling `inviteOwner` against a closed port throws `LumeApiError` `client.api.unreachable`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/30
<!-- SECTION:FINAL_SUMMARY:END -->
