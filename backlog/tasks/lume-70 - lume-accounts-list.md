---
id: LUME-70
title: lume accounts list
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T22:52:00Z'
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

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from lume-cli `docs/commands/accounts-list.md`, `docs/patterns/*`, and lume-api's `list-accounts.md` and `paging.md`.

1. Upgrade `@cantilevr/lume-api-admin-client` from 1.5.0 to 1.6.0, the first version with `listAccounts` (and the `paging.limit.invalid` and `paging.cursor.invalid` codes). Add `listAccounts` to `api/client.ts`.
2. `src/commands/accounts/list.ts`, extending `LumeCommand`, with `--limit` (an integer), `--after` and `--all`. `--all` is `exclusive` with `--limit` and `--after` (oclif, exit 2). Add an `accounts` topic to `package.json`.
3. `--limit` is checked before anything is sent, against the client's `ListAccountsQueryParams` schema. Outside 1 to 200 it exits 2 as `cli.flag.invalid`, with `--limit: from 1 to 200`.
4. Without `--all`: one call with `after` and `limit` (50 by default). With `--all`: follow `next` with `limit` 200 until it is null, one call after another.
5. Output:
   - The default is a table on stdout: ID, NAME, OWNERS, PRODUCTS, OPENED. Owners and products are joined with `, `, and an empty list leaves a blank cell. OPENED is `openedAt`'s UTC date. With no accounts, only the header prints. When there's another page, `More: --after <next>` goes to stderr.
   - The generic table goes in `src/output/table.ts`, and the account rows in `src/accounts/`.
   - With `--json`, the command returns `{items, next}`, with `total` left out. Under `--all`, `next` is null. There's no `More:` line under `--json`.
6. `output/errors.ts`: map the `limit` field to `--limit` and `after` to `--after`. Add field sentences: `paging.limit.invalid` reads "from <min> to <max>", and `paging.cursor.invalid` reads "not a cursor this list gave. Start again without `--after`."
7. Tests: command tests with MSW cover the query sent, the table, the `More:` line, `--after`, `--all` across pages, `--json` with and without `--all`, the exclusive flags, the `--limit` checks, and both API refusals. Add rows to `errors.test.ts`.
8. Docs: `accounts-list.md` gets the `--limit` check before sending, the refusal sentences, the `--json` shape, the OPENED date and empty cells. `commands.md`'s code tree gets `accounts/`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed in chat:
  - `--limit` is checked before sending, from 1 to 200, as `lume products` checks its flags. The doc only listed the API's "At most 200.", which is wrong for 0.
  - OPENED is the UTC date.
  - `--json` prints only `items` and `next`. The API always sends `total: null`.
  - Several owners or products are joined with `, `, an empty list is a blank cell, and no accounts prints the header only.
<!-- SECTION:NOTES:END -->
