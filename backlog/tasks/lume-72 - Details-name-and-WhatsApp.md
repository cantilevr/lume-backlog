---
id: LUME-72
title: 'Details: name and WhatsApp'
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-05T02:39:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-71
type: feature
project: lume-console
ordinal: 72000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4: Account details.

Built from: lume-console docs/pages/details.md, patterns/forms.md; designs #details, #details-changed, #details-errors, #details-saving, #details-saved, #details-stale, #details-failed, #details-leave, #details-read-only, #skeleton-details

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

This task closes the slice. Check, in production: a name and WhatsApp edit in Console shows on the home, and the new name in `lume accounts list --json`.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Saving the name and WhatsApp shows them on the home
- [x] #2 A refusal shows on its field; leaving with unsaved changes asks first
- [x] #3 The details page's states for these fields show as designed, in both languages, and an end-to-end test changes the details
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/details.md`, `patterns/forms.md`, `data.md`, `errors.md`, `testing.md`, `features.md`; designs [details](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details), [details-changed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details-changed), [details-errors](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details-errors), [details-saving](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details-saving), [details-saved](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details-saved), [details-stale](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details-stale), [details-failed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details-failed), [details-leave](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details-leave), [details-read-only](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details-read-only), [skeleton-details](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#skeleton-details). The logo is LUME-74.

```mermaid
flowchart TB
  route["settings/details.tsx: needs account:accounts:view, head 'Details · {account} · lume', pendingComponent DetailsSkeleton"] --> page["pages/details-page.tsx"]
  page --> hdr["PageHeader: Details, and its hint"]
  page --> can{"account:details:change?"}
  can -- no --> dl["DescriptionList: name, WhatsApp or Not set"]
  can -- yes --> form["LumeForm"]
  form --> tf["TextField name, TextField whatsapp (tel), starting formatted"]
  form --> fa["FormAlert: a refusal, Couldn't save, or stale with Load the latest"]
  form --> act["FormActions: Save, Discard, Saved for 3 seconds"]
  form --> guard["LeaveGuard: useBlocker's dialog, and the browser's warning"]
  hook["api/use-change-account-details.ts: useAction, setQueryData, my accounts invalidated"] --> api[("PATCH /accounts/{id}")]
  form -. action .-> hook
```

- **Client** bumped to 1.7.0, which has `changeAccountDetails`.
- **`platform/forms`** gains what `forms.md` describes and the sign-in form didn't need:
  - Changed means a trimmed value differs from the starting one, `null` and `""` being the same: Save is disabled until then, and Discard appears, which resets to the starting values.
  - Save sends only the changed fields, an emptied optional field as `null`, and `version` from the starting point whenever the request schema has one (agreed), so `defaults: account` is all a page passes.
  - The answer becomes the starting point, with its version; "Saved" shows beside Save for 3 seconds, said politely to a screen reader.
  - `conflict.stale` is a failure of its own: `FormAlert` shows it as a neutral alert with "Load the latest", which reloads the starting point from the page (`onLoadLatest`) and resets the form to it (agreed: what was typed goes).
  - `FormActions`: Save (`isPending`, `useDelayedPending`'s spinner), Discard, Saved.
  - `LeaveGuard`, drawn by `LumeForm`: TanStack Router's `useBlocker` with "Discard your changes?", Discard and Keep editing, and the browser's own warning on closing the tab. `useConfirmLeaving()` lets an action that leaves after calling the API ask first: signing out awaits it, then navigates with `ignoreBlocker` (agreed).
  - Text from `forms.md`'s table in `platform`'s locales.
- **`ui/`**: an alert with a message and an action button, for the stale alert; a muted status line for "Saved"; whatever else the page needs, named for what it is.
- **`features/account`**: `useChangeAccountDetails` as `data.md` shows; `DetailsPage`; `DetailsSkeleton`, with the logo's placeholder from the design (it shows once the page loads its own data, as the home's); the WhatsApp formatting moved out of `AccountSummary` into one file both use (agreed); `details.md`'s text for the name and WhatsApp.
- A reload in the background leaves the form alone, as `data.md` says (agreed, the edge of an untouched form showing older values skipped).
- **Tests**: the page's (read-only or the form; what Save sends; the name refused before sending, the WhatsApp by the API; the new values on the home; `axe`; Portuguese); `platform/forms` with a small form of its own (changed, Discard, patch and version, Saved, stale and Load the latest, Couldn't save, leaving); the hook's; the new `ui/` parts; end to end, changing the details and seeing them on the home.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Client bumped to 1.7.0. `useChangeAccountDetails` wraps the generated mutation in `useAction`; on success it sets the account in the cache, invalidates your accounts (the shell's switcher shows the name) and invalidates the router, so the tab's title follows a new name. `useReloadAccount` refetches the account past `staleTime`, for "Load the latest".
- `useLumeForm` takes `edits: { valuesOf, loadLatest }`. Changed means a trimmed value differs from the starting one, `""` and `null` being the same. An emptied field whose request schema accepts `null` is checked and sent as `null`. `version` is never a field: it rides in `defaults`, is excluded from changes and from the fields a refusal can land on, and is sent with every save.
- While saving the fields are **read-only, not disabled** (forms.md said disabled; agreed): disabling the input you pressed Enter in drops focus to `<body>`, against "focus stays where it was". forms.md now says so.
- "Saved" is held as the time of the latest save, so a second save restarts its 3 seconds, and it goes on any change, Discard and typing back included.
- `conflict.stale` is a `Failure` with `loadLatest`; `FormAlert` draws it as `NoticeAlert`. While the latest loads, its button spins and Save is held. If the latest can't load, the alert says "Check your connection and try again." (`checkConnection`), since "Couldn't save" would be wrong there (agreed).
- Leaving: `LeaveGuard` (in `LumeForm`, only for editing forms) uses `useBlocker` with the browser's own warning; it also registers with `platform/forms/leaving.ts` while the form is changed, and `confirmLeaving()` opens the same dialog for an action that calls the API before it moves. Signing out awaits it, then navigates with `ignoreBlocker`. A session ending (`endSession`) also navigates with `ignoreBlocker`, so a 401 never shows the dialog.
- `ui/`: `NoticeAlert`, `FieldActions` (with a polite status region), `ConfirmDialog`, `FormSkeleton`; `PageHeaderSkeleton` takes `hasDescription`.
- The end-to-end seed invites owners with `--language en`: `lume invite` defaults to Portuguese, and the tests are in English (testing.md). The sign-in spec only checked the account's name, which reads the same in both.
- Checked by hand against a stub API in the dev server: idle, changed, refused, stale, couldn't save, saving, saved and leaving match the designs (the logo and its separator come with LUME-74).
- A fresh-context review found: "Saved" coming back after Discard and not restarting on a second save; a 401 caught by the leave dialog; "Load the latest" with no pending state; the tab title keeping the old name; a refusal on `version` showing nowhere; a missing `axe` check on the read-only state; thin Portuguese coverage. All fixed and tested. It also found focus falling to `<body>` after Discard and after "Load the latest", since the pressed button goes away: both now move focus to the form's first field (agreed), once the reset has rendered.
- The details page's leave tests move through `router.navigate` rather than clicking the sidebar's Home: hovering it can open its Radix tooltip, which needs a `ResizeObserver` jsdom lacks, and made the test flaky. The blocker catches both the same way.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/14
<!-- SECTION:FINAL_SUMMARY:END -->
