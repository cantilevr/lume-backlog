---
id: LUME-177
title: lume-console builds without deprecated APIs
status: In Progress
assignee: []
created_date: '2026-12-10T22:06:13Z'
updated_date: '2026-12-11T12:06:00Z'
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
- [ ] #1 Lint fails when the code uses a deprecated API
- [ ] #2 The app and its tests use no deprecated API
- [ ] #3 Pages load their data as before: the existing unit and e2e tests pass unchanged
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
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
- The jsdom `matchMedia` stub drops the deprecated `addListener` and `removeListener`, if nothing in the tests calls them.
- `docs/conventions.md`'s "Rules lint enforces" names the rule; `docs/patterns/data.md` names `query` where it names `prefetchQuery`.
- Existing unit and e2e tests stay as they are, except where they call a deprecated API themselves.
<!-- SECTION:PLAN:END -->
