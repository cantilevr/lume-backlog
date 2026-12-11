---
id: LUME-177
title: lume-console builds without deprecated APIs
status: Done
assignee: []
created_date: '2026-12-10T22:06:13Z'
updated_date: '2026-12-11T12:18:00Z'
labels: []
dependencies: []
type: chore
project: lume-console
ordinal: 152000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`@tanstack/react-query` 5.108 deprecates `prefetchQuery`, `fetchQuery`, `ensureQueryData` and their infinite versions in favour of `queryClient.query(...)`; a later major removes them. LUME-139 added a `prefetchQuery` call and nothing caught it: TypeScript does not report deprecated APIs, and `tseslint.configs.recommended` leaves out `@typescript-eslint/no-deprecated`, which needs the type information the lint config already has (`projectService`). Turned on today, the rule finds 23 uses across `src/` and `test/`: the Query methods above, `addListener`/`removeListener`, and React's `FormEvent` type.

With the rule on, a dependency bump that deprecates something we use fails lint, Renovate's pull requests included, so the migration happens with the upgrade. lume-api is already covered: `allWarningsAsErrors` fails its build on Kotlin deprecations.

Built from: lume-console eslint.config.js; src/app/routes/_signedIn.tsx; src/features/account/api/use-account.ts; src/features/account/api/use-my-accounts.ts; src/features/cellar/api/use-wine-counts.ts; src/features/cellar/api/use-wines.ts; src/features/identity/api/use-me.ts; src/platform/access/needs.ts; src/ui/form.tsx; test/features/cellar/api/use-wines.test.tsx; test/platform/access/in-account.tsx; test/platform/api/query-client.test.ts; test/setup-jsdom.ts; test/ui/form.test.tsx

Integration branch: chore/no-deprecated-apis
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Lint fails when the code uses a deprecated API
- [x] #2 The app and its tests use no deprecated API
- [x] #3 Pages load their data as before: the existing unit and e2e tests pass unchanged
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Turn on `@typescript-eslint/no-deprecated` as an error in `eslint.config.js`, in the block for `**/*.{ts,tsx}`, which already has `projectService`; so it covers `src/` and `test/`.
- Move every TanStack Query call to the replacement its deprecation names, keeping what each call does:
  - `ensureQueryData(q)` → `query({ ...q, staleTime: "static" })`: returns what's cached, even if stale or invalidated, and fetches only when nothing is (`isSignedIn`, the signed-in layout's loader, `loadAccount`, `loadMyAccounts`, `startingPoint`, `needs`, `needsModule`).
  - `ensureInfiniteQueryData(q)` → `infiniteQuery({ ...q, staleTime: "static" })` (`loadWines`).
  - `fetchQuery(q)` → `query(q)` (`useReloadAccount`, `loadAccount`'s retry after a failure), and `fetchInfiniteQuery` → `infiniteQuery` in the tests.
  - `prefetchQuery(q)` → `query(q)` with its failure dropped, so `loadWineCounts` still never throws and the card shows the failure; `data.md` says how.
- `React.FormEvent`, deprecated in `@types/react`, becomes `React.SubmitEvent` in `ui/form.tsx` and its test.
- The jsdom `matchMedia` stub keeps `addListener` and `removeListener`, which `MediaQueryList` still declares, each with the rule disabled on its line and why.
- `docs/conventions.md`'s "Rules lint enforces" names the rule; `docs/patterns/data.md` names `query` where it named `prefetchQuery`.
- Existing unit and e2e tests stay as they are, except where they call a deprecated API themselves.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `query({ ...q, staleTime: "static" })` keeps `ensureQueryData`'s behaviour exactly: in query-core 5.108 `isStaleByTime("static")` is false whenever there is data, before it looks at `isInvalidated`, so cached data is returned even after an invalidation, as before. The routes' re-run on an access change still comes from the router being invalidated, not from these calls.
- `query` defaults `retry` to `false` when unset, as `fetchQuery` did; the client's own default is already `false`.
- `loadWineCounts` is `await queryClient.query(...).catch(() => undefined)`, TanStack's own suggestion for `prefetchQuery`; `promise/prefer-await-to-then` allows `.catch`.
- `test/setup-jsdom.ts` can't drop `addListener`/`removeListener`: `satisfies MediaQueryList` needs them, since the DOM type still declares them. Declaring them in a stub isn't using them, so each line disables the rule with its reason, as the repo already does for `consistent-type-definitions` where a type forces it. `docs/conventions.md` says when that's allowed.
- No lint rule in this repo has a test. Criterion #1 is verified by the check below rather than a test, as agreed with the user in review.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/45
<!-- SECTION:FINAL_SUMMARY:END -->
