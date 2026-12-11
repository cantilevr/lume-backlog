---
id: DRAFT-1
title: Value types rebuilt from stored rows without the request's checks
status: Draft
assignee: []
created_date: '2026-12-09T23:30:34Z'
labels: []
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Every repository in lume-api rebuilds a row's values with the same validating `of` a request uses (`AccountName.of`, `Email.of`, `TranslatedText.of`, `Grape.of`...). So a row that was valid when written can fail to load once a rule changes: a limit lowered, a rule that depends on the clock. LUME-131 met the clock case and added `Vintage.stored(year)`, which rebuilds a stored vintage without checking it against today.

The user decided (2026-12-09, during LUME-131) that every value type gets a `stored` factory that trusts the row, its own checks being the database's constraints, and every repository rebuilds values with it. Konsist rules enforce the correct use: `stored` called only from a module's `adapter/persistence`, and a repository never rebuilding a value with `of`.

Project: lume-api. Touches every module's value types and repositories, `shared`'s included; the pattern goes in `patterns/modules.md` and the rules in `conventions.md`'s structural rules. Not yet planned: whether `of` and `stored` share a name scheme across ids too, and how the rules tell a value type.
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
