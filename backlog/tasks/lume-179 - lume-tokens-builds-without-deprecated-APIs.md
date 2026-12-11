---
id: LUME-179
title: lume-tokens builds without deprecated APIs
status: Done
assignee: []
created_date: '2026-12-10T22:06:19Z'
updated_date: '2026-12-11T12:07:00Z'
labels: []
dependencies: []
type: chore
project: lume-tokens
ordinal: 154000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
LUME-139 added a call to an API its library had deprecated (`prefetchQuery`, in lume-console) and nothing caught it: TypeScript does not report deprecated APIs, and `tseslint.configs.recommended` leaves out `@typescript-eslint/no-deprecated`. lume-tokens has no deprecated uses today; the rule keeps it that way.

With the rule on, a dependency bump that deprecates something we use fails lint, Renovate's pull requests included, so the migration happens with the upgrade. lume-api is already covered: `allWarningsAsErrors` fails its build on Kotlin deprecations.

Built from: lume-tokens eslint.config.js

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
- Turn on `@typescript-eslint/no-deprecated` as `error` in `eslint.config.js`. The rule needs type information, which lint doesn't have today: give the TypeScript files it through `parserOptions.projectService`, and leave the `.js` and `.mjs` config files out with `tseslint.configs.disableTypeChecked`, since `tsconfig.json` doesn't include them.
- Run `pnpm lint` to confirm nothing in lume-tokens uses a deprecated API today.
- Name the rule in `docs/README.md`'s "Checks" row, so a dependency bump that deprecates something we use is known to fail lint.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `pnpm lint` passed with the rule on: lume-tokens uses no deprecated API today, so nothing needed migrating.
- Only `build.ts` is type-checked by lint; `eslint.config.js` and `commitlint.config.mjs` keep the untyped rules, as in lume-cli.
- No test was added: lume-tokens has no tests, and a lint rule belongs to the linter. The criterion is verified by the check below.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-tokens/pull/4
<!-- SECTION:FINAL_SUMMARY:END -->
