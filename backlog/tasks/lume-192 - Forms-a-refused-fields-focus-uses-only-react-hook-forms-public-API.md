---
id: LUME-192
title: 'Forms: a refused field''s focus uses only react-hook-form''s public API'
status: In Progress
assignee: []
created_date: '2026-12-11T16:56:59Z'
updated_date: '2026-12-13T17:54:00Z'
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
- [ ] #1 A refusal of offers.2.price focuses that field, and a refusal of grapes[2] focuses grapes, with useLumeForm's existing tests of a refused field's focus passing unchanged
- [ ] #2 use-lume-form.ts reads nothing from react-hook-form's control
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- In `src/platform/forms/use-lume-form.ts`, move `focusFirstError`'s focusing into one function, `focusDeepest(methods, path)`: it calls `methods.setFocus` on the path, then on each shorter one (`pathsUp`), until `document.activeElement` changes, and answers whether it did.
- `focusFirstError` and `showUnderFields` both call it; `showUnderFields` passes `pathOf` of the first refusal's field.
- Delete `registeredOn` and the `fieldOf` import, so the file reads nothing from `methods.control` but `control` itself (for `useWatch`).
- No change in behaviour, so no doc changes: `docs/patterns/forms.md` ("A refusal tied to a field") already says what happens.
- Tests: the existing focus tests stay unchanged; add a focus check to the `grapes[1]` refusal test, since no test checks that focus yet.
<!-- SECTION:PLAN:END -->
