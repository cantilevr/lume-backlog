---
id: LUME-192
title: 'Forms: a refused field''s focus uses only react-hook-form''s public API'
status: Done
assignee: []
created_date: '2026-12-11T16:56:59Z'
updated_date: '2026-12-13T18:09:00Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`registeredOn`, in lume-console's `src/platform/forms/use-lume-form.ts`, reads `methods.control._fields` to find the deepest registered field an API refusal's path names, so `showUnderFields` can focus it (`offers.2.price`, or `grapes` for `grapes[2]`). react-hook-form says `control`'s properties are for internal use only: they aren't part of its public API, and a release can change them without notice.

`focusFirstError`, in the same file, already does this with the public API only (LUME-150): it calls `methods.setFocus` on the deepest path, then on each shorter one (`pathsUp`), until `document.activeElement` changes. `showUnderFields` should focus the same way, so `registeredOn` and its `fieldOf` fallback go.

Decided with the user (2026-12-13): no lint rule against reading `control`'s internals; this is its one use.

Type: chore, no change in behaviour.

Built from: lume-console `src/platform/forms/use-lume-form.ts`

Integration branch: chore/console-upkeep
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A refusal of offers.2.price focuses that field, and a refusal of grapes[2] focuses grapes, with useLumeForm's existing tests of a refused field's focus passing unchanged
- [x] #2 use-lume-form.ts reads nothing from react-hook-form's control
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- In `src/platform/forms/use-lume-form.ts`, `showUnderFields` and `focusFirstError` share one function, `focusDeepest(methods, path)`, which focuses with `methods.setFocus` only.
- Delete `registeredOn` and the `fieldOf` import, so the file reads nothing from `methods.control`; `control` itself still goes to `useWatch`, which is its public use.
- Widened with the user (2026-12-13), see Implementation notes: `focusFirstError` resolves once its focus has run, and `ConfirmDialog` waits for it before falling back to its opener.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- react-hook-form's `setFocus` focuses in a `setTimeout` (7.92.0), and only a registered field. So `focusFirstError`'s old loop ("setFocus each shorter path until `document.activeElement` changes") never stopped early: every path was asked, and it always answered `false`. `focusDeepest` now asks from the list down to the path itself, so the deepest registered field is focused last and keeps focus (`offers.0.price`, `grapes` for `grapes.2`, `name` for `name.pt`; a whole list, as `offers`, focuses nothing).
- `focusFirstError` always answering `false` meant that, on a refused Save and publish, `ConfirmDialog` focused Publish first and react-hook-form's timeout then moved focus to the field. The user chose to fix this here.
- It can't truthfully answer "did I move focus" through the public API: on a refusal by Console's own checks, `handleSubmit` has already focused the field before the dialog closes. Decided with the user: `focusFirstError` returns `Promise<void>` and resolves after one macrotask, which runs after react-hook-form's timeout. `ConfirmDialog`'s `focusOnClose` is awaited, and the dialog gives focus to its opener only if nothing has it (`document.activeElement` is `body`).
- No test checked focus on a refusal of an item of a list (`grapes[1]`), so one line was added to that test.
- Behaviour change, beyond the chore: on a refused Save and publish, Publish no longer takes focus for a moment before the refused field does.
- The same check applies to the dialogs with no `focusOnClose` (leaving with changes, removing the logo, a photo or a sheet). If something else has focus when the dialog closes, such as the upload button `useFocusAfterRemoving` focuses, it keeps focus instead of the opener taking it back. When nothing has focus, the opener gets it back, as before.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/58
<!-- SECTION:FINAL_SUMMARY:END -->
