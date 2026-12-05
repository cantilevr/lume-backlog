---
id: LUME-72
title: 'Details: name and WhatsApp'
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-05T01:50:00Z'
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
- [ ] #1 Saving the name and WhatsApp shows them on the home
- [ ] #2 A refusal shows on its field; leaving with unsaved changes asks first
- [ ] #3 The details page's states for these fields show as designed, in both languages, and an end-to-end test changes the details
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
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
