---
id: LUME-70
title: lume accounts list
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
labels:
  - cli
milestone: m-0
dependencies:
  - LUME-69
type: feature
project: lume-cli
ordinal: 70000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3: Products and the admin list.

Built from: lume-cli docs/commands/accounts-list.md

This task closes the slice. Check, in production: the home shows the products `lume products on` turned on, and `lume accounts list` shows the same account and products.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `lume accounts list` prints one page of accounts, sorted by name, with owners, products and when each opened, as docs/commands/accounts-list.md shows; 50 a page, or `--limit` up to 200
- [ ] #2 When there's another page, a `More: --after <cursor>` line goes to stderr; `--after` continues from it
- [ ] #3 `--all` follows the cursors to the end, 200 a page, and can't be used with `--limit` or `--after`; `--json` prints the page as the API sends it, or every item with `next` null under `--all`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
