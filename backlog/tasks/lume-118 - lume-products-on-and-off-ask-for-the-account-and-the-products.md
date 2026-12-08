---
id: LUME-118
title: lume products on and off ask for the account and the products
status: To Do
assignee: []
created_date: '2026-12-08T15:16:20Z'
labels:
  - cli
milestone: m-0
dependencies:
  - LUME-116
type: feature
project: lume-cli
ordinal: 93000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume invite asks for what it needs when run at a terminal with none of its flags; lume products on and off require --account and --products. They ask too, the same way: with none of their flags, at a terminal and without --json, on stderr. The account is picked from a searchable list of every account, with its name and owners, loaded through the admin client's listAccounts across every page. The products offered are only those that would change: on lists the products the account doesn't have, off those it has, with none ticked; when there is none, it says so and stops, sending nothing. The lists stop at their ends, as invite's do. Then it turns them on or off and prints what the flags would. products.md gets a "When it asks" section, as invite.md has.

Built from: lume-cli src/commands/products/on.ts, src/commands/products/off.ts, src/products/flags.ts, src/invite/questions.ts, src/accounts/page.ts; docs/commands/products.md, docs/commands/invite.md, When it asks; doc-10
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Run with no flags at a terminal, lume products on and off let you pick the account from a list you can search by name, showing each account's owners
- [ ] #2 on offers only the products the account doesn't have, off only those it has; with none to offer it says so and sends nothing
- [ ] #3 What you pick is turned on or off and printed as with flags
- [ ] #4 With --json, or not at a terminal, a missing flag is still refused as before
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
