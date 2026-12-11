---
id: DRAFT-1
title: 'Forms: an API refusal''s focus without react-hook-form''s internals'
status: Draft
assignee: []
created_date: '2026-12-11T16:56:59Z'
labels:
  - console
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`registeredOn`, in lume-console's `src/platform/forms/use-lume-form.ts`, reads `methods.control._fields` to tell whether an API refusal's path names a registered field, so focus can move to the deepest one (`offers.2.price`, or `grapes` for `grapes[2]`). react-hook-form says `control`'s properties are for internal use only: they aren't part of its public API, and a release can change them without notice.

Found during LUME-150 (2026-12-11): that task's `focusFirstError` first used `control._focusError`, and the user asked for it to use only the public API. It now tries the deepest path with `methods.setFocus`, then each shorter one, until focus moves. The user asked for this draft so that `registeredOn` does the same.

Project: lume-console (`platform/forms`). No change in behaviour: `useLumeForm`'s tests of a refused field's focus should pass unchanged.
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
