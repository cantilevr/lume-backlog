---
id: LUME-178
title: lume-cli builds without deprecated APIs
status: To Do
assignee: []
created_date: '2026-12-10T22:06:16Z'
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
- [ ] #1 Lint fails when the code uses a deprecated API
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
