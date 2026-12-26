---
id: LUME-377
title: 'lume-console: the ban on types from api/ stops reading a deprecated property'
status: Done
assignee: []
created_date: '2026-12-25T19:52:51Z'
updated_date: '2026-12-26T01:31:00Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
ordinal: 298000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`noApiTypes` in `eslint.config.js` refuses a type taken from a feature's `api/`. For `import("…/api/…")` as a type, it finds the path through `TSImportType`'s `argument`, which typescript-eslint marks deprecated in favour of `source`. Once an upgrade removes `argument`, that selector would match nothing, and lint would pass those imports without an error. LUME-361's `noParentImportExpression`, in the same file, already reads `source`.

Integration branch: chore/api-types-lint

Docs to update: none
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Lint fails on `import("./api/…")` and `import("@/features/…/api/…")` used as a type, in a feature's pages, components and `index.ts`, and in `app/shell/`
- [x] #2 Lint passes on the same kind of import from a feature's `model/`
- [x] #3 No selector in `eslint.config.js` reads a property typescript-eslint marks deprecated
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `noApiTypes`' selector for `import("…/api/…")` as a type reads `TSImportType`'s `source` instead of the deprecated `argument`: `TSImportType[source.value=…]`. The pattern it matches stays the same.
- Compare every other property the selectors in `eslint.config.js` read with those typescript-eslint marks deprecated.
- Check it by linting those imports, from `api/` and from `model/`, as the contents of a page, a component, an `index.ts` and a shell file.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `argument` was the only deprecated property a selector read. Among the others, `computed` is deprecated only on an enum member; the selectors read it on `MemberExpression`.
- `docs/conventions.md` describes what is refused, not how, so it doesn't change.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-console/pull/93
<!-- SECTION:FINAL_SUMMARY:END -->
