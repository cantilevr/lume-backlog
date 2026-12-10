---
id: LUME-177
title: lume-console builds without deprecated APIs
status: To Do
assignee: []
created_date: '2026-12-10T22:06:13Z'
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
