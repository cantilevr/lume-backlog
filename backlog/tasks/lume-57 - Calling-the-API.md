---
id: LUME-57
title: Calling the API
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T20:03:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-56
type: feature
project: lume-console
ordinal: 57000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 2: Sign in, and land on your account.

Built from: lume-console docs/patterns/data.md, errors.md, routing.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Calls go through @cantilevr/lume-api-client and one hook per use case in each feature's api/ folder; the dev server reaches the API through the /api proxy
- [ ] #2 A 401 sends you to /sign-in?ended once GET /identity/me has answered in this tab, and to /sign-in before that
- [ ] #3 Console opening, moving between pages and a running action show as patterns/data.md says, with its pendingMs and pendingMinMs; the opening state as designed (#opening)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add `@cantilevr/lume-api-client` (with `zod`), and `msw` for tests.
- `platform/api/`: `configureApi()` calls the client's `configure({ baseUrl: VITE_API_URL })`; `makeQueryClient(onSessionEnded)` sets `staleTime` 30 s, `refetchOnWindowFocus`, `retry: false`, and a `QueryCache` and `MutationCache` `onError` that, on a 401 once `GET /identity/me` has data in this tab's cache, clears the cache and calls `onSessionEnded`, which `main.tsx` wires to `/sign-in?ended`.
- `vite.config.ts`: a `/api` proxy to the local API (`localhost:8080`), for `vite` and `vite preview`, stripping `/api`.
- `features/identity/api/use-me.ts`: `useMe()` reads Orval's `getMe` query options with `useSuspenseQuery`; `meQuery` is what the route loads.
- `app/routes/_signedIn.tsx`: `beforeLoad` ensures you are loaded; a 401 there redirects to `/sign-in`; sets Sentry's user (id only); its `pendingComponent` is the opening spinner. `_signedIn/index.tsx` is `/`, drawing nothing until LUME-64 sends you on. No `/sign-in` route yet (LUME-61): tests check the address.
- Router: `defaultPendingMs: 300`, `defaultPendingMinMs: 500`.
- `ui/`: the opening's centred spinner (`PageSpinner`), and a `pending` state on `Button`: disabled at once, a spinner once `useDelayedPending` (in `platform/`) says so: after 300 ms, for at least 500 ms.
- `platform/testing`: `renderRoute(path, { as })`, `answer` and `refuse` with MSW; `test/builders/identity.ts` `aMe()`.
- The e2e smoke test answers `/api/**` with a 401 through `page.route`, until LUME-60 brings the API, and checks Console lands on `/sign-in` without errors.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: the opening spinner is timed by the router's `pendingMs`/`pendingMinMs`, not `useDelayedPending`, which can't hold a spinner after it unmounts; `useDelayedPending` is for buttons. Noted under Docs to update.
- Agreed: only `useMe` now; your accounts and the account come with their routes in LUME-64.
<!-- SECTION:NOTES:END -->
