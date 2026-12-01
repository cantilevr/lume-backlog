---
id: LUME-35
title: Deploys, versions and headers
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T23:39:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-33
  - LUME-34
type: chore
project: lume-console
ordinal: 35000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-console docs/conventions.md Deploys, Security headers; doc-6 Versions
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A merge into the integration branch gets a version, 0.1.0 first and then a patch each time, tagged, and is served at app.lumeserve.com; a push to main never releases
- [x] #2 `_headers` sends the Content-Security-Policy, Referrer-Policy, X-Content-Type-Options and Permissions-Policy in docs/conventions.md, with production's addresses, UPLOAD_ORIGIN and FILES_ORIGIN
- [x] #3 A thrown error reaches Sentry with the environment and the commit as release
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- **Versions.** `scripts/version.sh <latest tag>` prints `0.1.0` with no tag, otherwise the next patch. `version.yml` comments on each pull request into a branch other than `main` with the version merging it releases. `release.yml`, on a merge into a branch other than `main`, creates the tag and GitHub release `v<version>` at the merge commit. Nothing runs on `main`, nothing is written back to the repo.
- **Production.** Agreed with the user: Console follows doc-6, Until staging exists. Pages' production branch stays `main` (LUME-34), so a version reaches app.lumeserve.com when `main` is fast-forwarded. conventions.md's Deploys table is corrected.
- **`_headers`.** `build/headers.ts` exports `headersFor({ apiUrl, uploadOrigin, filesOrigin, sentryDsn })`, returning the file with the policy in conventions.md (Security headers). A Vite plugin in `vite.config.ts` emits it into `dist/`. Sentry's ingest origin comes from the DSN; the API's origin only when `VITE_API_URL` is absolute; unset values are left out. Tested with Vitest.
- **Sentry.** `@sentry/react`, started by `startSentry()` in `src/platform/errors/sentry.ts`, called from `main.tsx`, only when `VITE_SENTRY_DSN` is set. Environment from `VITE_SENTRY_ENVIRONMENT`; release from Pages' `CF_PAGES_COMMIT_SHA`, passed into the build by `vite.config.ts`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The planned `.npmrc` line `//npm.pkg.github.com/:_authToken=${NODE_AUTH_TOKEN}` was dropped: pnpm 12 ignores env vars in a repository's `.npmrc` credentials ("environment variables are not expanded in repository-controlled registry credentials"). Pages' build still can't install `@cantilevr/lume-tokens`. pnpm's supported way is an env var, such as `pnpm_config__auth` = `{"https://npm.pkg.github.com":{"@cantilevr":{"authToken":"${NODE_AUTH_TOKEN}"}}}`, set on the Pages project: a lume-infra change, raised with the user, not made here.
- `ImportMetaEnv` is augmented in `src/platform/errors/env.d.ts` as an interface, with the same lint exception `router.tsx` uses.
- `build/` is type-checked by `tsconfig.node.json`; it sits outside `src/`, so the boundaries rules don't apply to it.
- A build with a real-looking but fake DSN fails the end-to-end test, since Sentry then tries to reach it; CI builds without a DSN, as previews do.
- No test for `scripts/version.sh`, as with lume-tokens' and lume-api's: the first release after merge checks it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/3
<!-- SECTION:FINAL_SUMMARY:END -->
