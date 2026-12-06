---
id: LUME-74
title: 'Details: the logo'
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-06T16:11:00Z'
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
- [x] #1 An owner picks a logo, sees its preview, saves it and removes it, and the home shows it
- [x] #2 The logo's states on the details page show as designed, in both languages, and an end-to-end test changes the logo
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Client bumped to 1.8.0. `usePrepareLogoUpload`, `useChangeLogo` and `useRemoveLogo` go through `useAction`; the change and the removal put the account in the cache and invalidate your accounts. The storage `PUT` is `api/upload-to-storage.ts`, a plain `fetch`; a refusal or no answer from storage throws a `LumeApiError` with `status: null` and `client.api.unreachable`, so it reads as no answer, with no reference.
- Components may not import the client, so the check before sending is `checkedLogo(file)`, beside `usePrepareLogoUpload`: it parses the request's own schema and names the code with `codeOf`, so Console writes no rule of its own. An empty type is refused as the wrong type; exactly 2,097,152 bytes is accepted.
- `account.logo.too_large`'s `{{size}}` comes from the picked file, through i18next's number format with one decimal (3.4 MB, 3,4 MB). The API's own `wrong_type`/`too_large` on `key` is shown with the same sentence and the file's size, since the API's params don't carry it. `account.logo.not_uploaded` has `logoFailed`'s sentence, as the page doc says.
- `useLumeForm` gains `takeVersion(sent, answered)`, as agreed: it moves the form's starting version only when `sent` is the form's own, and leaves what was typed. "Saved"'s timer moved out of `use-lume-form.ts` into `platform/forms/use-saved-for.ts`, which `LogoField` uses too.
- `ui/`: `ImageFrame` (initials from `ui/initials.ts`, now shared with `LogoAvatar`), `ImageField` (legend, frame, actions, hint with a polite status, or error with a footer), `FileButton` (the hidden `<input type=file>`, since pages and features may use no HTML elements; it clears its value so the same file can be picked again). The spinner over the frame is hidden from screen readers; the buttons carry `aria-busy`.
- `ConfirmDialog` now keeps itself open after confirming, for its owner to close, and its confirm takes `isPending`/`showsSpinner`: the logo's Remove waits in the dialog. Before, confirming also fired `onCancel` through Radix's close; the leave dialog closes itself either way, and its tests pass unchanged.
- After removing, focus goes to "Upload a logo", since the Remove button it would return to is gone. "Saved" shows after an upload only, as the designs show.
- The page shows `LogoField` in both branches: someone with the logo's permissions but not `account:details:change` gets the logo's buttons beside the values.
- jsdom lacks `URL.createObjectURL`: `test/setup-jsdom.ts` gives it one.
- The end-to-end logo test failed in WebKit only: WebKit blocks the upload from `https://localhost:4173` to `http://localhost:9000` as mixed content, `localhost` included (checked with a probe; Chromium allows it). As agreed, e2e storage is now served over https: `e2e/files-tls.sh` (the `files-tls` service) writes a self-signed certificate and a PKCS12 truststore into a `tls` volume; RustFS serves with it (`RUSTFS_TLS_PATH`), the AWS CLI trusts it with `AWS_CA_BUNDLE`, the API's JVM with `JAVA_TOOL_OPTIONS`, the browsers with `ignoreHTTPSErrors`. Production is https on both sides and unaffected.
- A fresh-context review found, and this pull request fixes:
  - **A real bug:** `onChanged?.(sent, await change.run(...))` skips its arguments when `onChanged` is undefined, so for someone who may change the logo but not the details (no form, so no `onChanged`), the change and the removal were never sent. Each call now runs before its answer is handed on; a test uploads as that person.
  - A file dropped where the logo takes none (no permission, or busy) opened in the tab: `ImageFrame` now always keeps a drop from the browser.
  - Focus fell to `<body>` after Cancel or a failed removal, since `ConfirmDialog` has no trigger for Radix to return to: it now gives focus back to what had it when it opened. After a removal with remove-only permission, focus goes to the logo's group (agreed).
  - Escape or Cancel while removing closed the dialog though the logo was still removed: the dialog now waits (agreed).
  - The storage `PUT` had no timeout: 60 seconds, then no answer (agreed).
  - "Saved" from an upload stayed through a removal: a removal hides it.
  - A file just over 2 MB read "2.0 MB": the size rounds up (agreed).
  - The upload's spinner shows at once, as designed, written into `data.md` as the exception (agreed). "Load the latest" failing shows under the logo, now in `details.md` (agreed).
  - The e2e certificate is made once per volume, for a year, and the API's truststore is a copy of the JVM's `cacerts` with it added, so public endpoints still work.
  - Tests for the drop rules, stale on Remove, the Console-bug sentence, no "Saved" after removing, the waiting dialog's spinner, focus after Cancel and failure, and the latest failing to load; docs for each.
- Not run locally: the end-to-end tests need a `read:packages` token; CI runs them, green in Chromium and WebKit.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/15
<!-- SECTION:FINAL_SUMMARY:END -->
