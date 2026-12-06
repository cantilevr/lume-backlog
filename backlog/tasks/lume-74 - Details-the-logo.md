---
id: LUME-74
title: 'Details: the logo'
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-06T14:02:00Z'
labels:
  - console
milestone: m-0
dependencies:
  - LUME-73
type: feature
project: lume-console
ordinal: 74000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 5: The logo.

Built from: lume-console docs/pages/details.md; designs #logo-none, #logo-uploading, #logo-done, #logo-too-large, #logo-wrong-type, #logo-failed, #logo-stale, #logo-remove, #logo-removing, #logo-remove-failed

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.

This task closes the slice. Check, in production: a logo uploaded in Console is served from files.lumeserve.com on the home.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 An owner picks a logo, sees its preview, saves it and removes it, and the home shows it
- [ ] #2 The logo's states on the details page show as designed, in both languages, and an end-to-end test changes the logo
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `docs/pages/details.md`, `patterns/forms.md`, `data.md`, `errors.md`, `access.md`, `testing.md`, `features.md`, and `lume-api`'s use cases Prepare a logo upload, Change the logo and Remove the logo; designs [logo-none](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#logo-none), [details](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#details), [logo-uploading](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#logo-uploading), [logo-done](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#logo-done), [logo-too-large](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#logo-too-large), [logo-wrong-type](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#logo-wrong-type), [logo-failed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#logo-failed), [logo-stale](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#logo-stale), [logo-remove](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#logo-remove), [logo-removing](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#logo-removing), [logo-remove-failed](https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs#logo-remove-failed).

```mermaid
flowchart LR
  subgraph ui["ui/"]
    IF["ImageFrame: the picture fitted whole, or the initials; dimmed with a spinner; a red border; takes a dropped file"]
    FB["FileButton: a Button that opens a hidden file input"]
  end
  subgraph account["features/account"]
    LF["components/logo-field.tsx"]
    P["api/use-prepare-logo-upload.ts, and the plain fetch PUT to storage"]
    C["api/use-change-logo.ts"]
    R["api/use-remove-logo.ts"]
    DP["pages/details-page.tsx"]
  end
  DP --> LF
  LF --> IF & FB
  LF --> P & C & R
  LF -. Remove .-> CD["ui/ConfirmDialog"]
```

- **Client** bumped to 1.8.0, which has `prepareLogoUpload`, `changeLogo` and `removeLogo`.
- **Hooks**, each through `useAction`: the change and the removal put the account in the cache and invalidate your accounts, as `useChangeAccountDetails` does, so the home and the switcher show the new logo.
- **`LogoField`** checks type and size first, shows the picked file at once from a `blob:` URL (revoked once done), then prepares, `PUT`s to storage and changes the logo. Its failures show under the logo: the code's sentence for `wrong_type`, `too_large`, `not_uploaded`; "Couldn't upload the logo. Try again." with the reference for no answer, a 5xx or the storage `PUT` failing; `consoleBug` for a Console bug; `conflict.stale` as the notice with "Load the latest"; nothing for `access.denied`/`product.off` (the toast). Removing likewise, with "Couldn't remove the logo. Try again.".
- **Versions (agreed):** `LogoField` sends the cache's version, the account it shows. The form gets `takeVersion(sent, answered)` and takes the logo's new version only when the logo was sent from the form's own version; otherwise it keeps its own, so a Save never overwrites someone else's change silently. "Load the latest" after a logo `stale` reloads the account only.
- **Skipped edge cases (agreed):** a Save and a logo upload at the same moment (the second gets `stale`); leaving during an upload (it completes, no guard); the flash from the preview to the stored logo.
- **Dropping (agreed):** a file dropped on the square counts only with the upload and change permissions, and not while one is uploading.
- **Tests:** `LogoField`'s states; the three hooks; the page (which buttons for which permissions, the form keeping its edits and taking the version); `ImageFrame` and `FileButton` in browser mode; end to end, uploading a PNG and seeing it on the home from storage.
<!-- SECTION:PLAN:END -->
