---
id: LUME-178
title: lume-cli builds without deprecated APIs
status: Done
assignee: []
created_date: '2026-12-10T22:06:16Z'
updated_date: '2026-12-11T12:06:00Z'
labels: []
dependencies: []
type: chore
project: lume-cli
ordinal: 153000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
LUME-139 added a call to an API its library had deprecated (`prefetchQuery`, in lume-console) and nothing caught it: TypeScript does not report deprecated APIs, and `tseslint.configs.recommended` leaves out `@typescript-eslint/no-deprecated`. lume-cli has no deprecated uses today; the rule keeps it that way.

With the rule on, a dependency bump that deprecates something we use fails lint, Renovate's pull requests included, so the migration happens with the upgrade. lume-api is already covered: `allWarningsAsErrors` fails its build on Kotlin deprecations.

Built from: lume-cli eslint.config.js

Integration branch: chore/no-deprecated-apis
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Lint fails when the code uses a deprecated API
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- Turn on `@typescript-eslint/no-deprecated` as `error` in `eslint.config.js`, with the other type-checked rules. The `.js` files that run with type checking disabled are left out, as the rule needs type information.
- Run `pnpm lint` to confirm nothing in lume-cli uses a deprecated API today.
- Add the rule to `docs/conventions.md`'s Code style table, so a dependency bump that deprecates something we use is known to fail lint.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `pnpm lint` passed with the rule on: lume-cli uses no deprecated API today, so nothing needed migrating.
- No test was added: `docs/patterns/testing.md` says lint rules aren't tested, as they belong to the linter. The criterion is verified by the check below.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/17
<!-- SECTION:FINAL_SUMMARY:END -->
