---
id: LUME-57
title: Calling the API
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T20:36:00Z'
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
- [x] #1 Calls go through @cantilevr/lume-api-client and one hook per use case in each feature's api/ folder; the dev server reaches the API through the /api proxy
- [x] #2 A 401 sends you to /sign-in?ended once GET /identity/me has answered in this tab, and to /sign-in before that
- [x] #3 Console opening, moving between pages and a running action show as patterns/data.md says, with its pendingMs and pendingMinMs; the opening state as designed (#opening)
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Add `@cantilevr/lume-api-client` (with `zod`), and `msw` for tests.
- `platform/api/`: `configureApi()` calls the client's `configure({ baseUrl: VITE_API_URL })`; `makeQueryClient(onSessionEnded)` sets `staleTime` 30 s, `refetchOnWindowFocus`, `retry: false`, and a `QueryCache` and `MutationCache` `onError` that, on a 401 once `GET /identity/me` has data in this tab's cache, clears the cache and calls `onSessionEnded`, which `main.tsx` wires to `/sign-in?ended`.
- `vite.config.ts`: a `/api` proxy to the local API (`localhost:8080`), for `vite` and `vite preview`, stripping `/api`.
- `features/identity/api/use-me.ts`: `useMe()` reads Orval's `getMe` query options with `useSuspenseQuery`; `meQuery` is what the route loads.
- `app/routes/_signedIn.tsx`: its `loader` ensures you are loaded; a 401 there redirects to `/sign-in`; sets Sentry's user (id only); its `pendingComponent` is the opening spinner. `_signedIn/index.tsx` is `/`, drawing nothing until LUME-64 sends you on. No `/sign-in` route yet (LUME-61): tests check the address.
- Router: `defaultPendingMs: 300`, `defaultPendingMinMs: 500`.
- `ui/`: the opening's centred spinner (`PageSpinner`), and a `pending` state on `Button`: disabled at once, a spinner once `useDelayedPending` (in `platform/`) says so: after 300 ms, for at least 500 ms.
- `platform/testing`: `renderRoute(path, { as })`, `answer` and `refuse` with MSW; `test/builders/identity.ts` `aMe()`.
- The e2e smoke test answers `/api/**` with a 401 through `page.route`, until LUME-60 brings the API, and checks Console lands on `/sign-in` without errors.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed: the opening spinner is timed by the router's `pendingMs`/`pendingMinMs`, not `useDelayedPending`, which can't hold a spinner after it unmounts; `useDelayedPending` is for buttons. Noted under Docs to update.
- Agreed: only `useMe` now; your accounts and the account come with their routes in LUME-64.
- Agreed: `platform/testing` may import `app/` (a lint exception, its own boundaries element), since `renderRoute` draws the real route tree.
- Agreed: `_signedIn` sets Sentry's user, your id only.
- `meQuery` is TanStack's `queryOptions` over Orval's `getGetMeQueryKey` and `getMe`: Orval's own query options allow `skipToken`, which `useSuspenseQuery` refuses.
- `_signedIn` loads you in its `loader`, so its `pendingComponent` covers the wait; `/` (`_signedIn/index.tsx`) draws nothing until LUME-64.
- A 401 is caught once, in the query client's `QueryCache` and `MutationCache` `onError`; "has answered in this tab" is whether `GET /identity/me` has data in the cache, so after the cache is cleared a later 401 goes to plain `/sign-in`.
- TanStack Router writes `/sign-in?ended` back as `?ended=`; LUME-61 reads whether `ended` is there.
- The client's retries are off in the jsdom tests, so a refusal answers at once.
- MSW 3 calls its unhandled-request option `onUnhandledFrame`.
- pnpm added `minimumReleaseAgeExclude` for `@cantilevr/lume-api-client@1.3.0`, since it is newer than the release-age gate.
- The e2e smoke test answers `/api/**` with a 401 until LUME-60 brings the API, and ignores the browser's own "status of 401" console line.
- Fresh review: `Button asChild` handed Slot two children and threw (fixed, with a test); you are kept in the cache with `gcTime: Infinity` (`setQueryDefaults` in the query client), since nothing observes the me query and after 5 minutes "has answered" turned false; only 401 `auth.required` ends the session, so sign-in's own `identity.link.invalid` never will; ending the session clears Sentry's user.
- `build/headers.ts` reads `process.env`, not `.env` files: harmless with the relative `/api`, which is `'self'`. A Pages preview without `VITE_API_URL` now calls `/api`, which Pages answers with `index.html`; previews can't sign in anyway.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/4
<!-- SECTION:FINAL_SUMMARY:END -->
