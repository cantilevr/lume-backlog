---
id: LUME-69
title: lume products on and off
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T21:04:00Z'
labels:
  - cli
milestone: m-0
dependencies:
  - LUME-68
type: feature
project: lume-cli
ordinal: 69000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 3: Products and the admin list.

Built from: lume-cli docs/commands/products.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `lume products on` and `off` with an account and products turn them on and off, safe to retry, with `--json`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from lume-cli `docs/commands/products.md`, `docs/patterns/*`, and lume-api's `turn-product-on.md` and `turn-product-off.md`.

1. Upgrade `@cantilevr/lume-api-admin-client` from 1.0.0 to 1.5.0, the first version with `turnProductOn` and `turnProductOff` (and the `account.account.not_found` code). Add both functions to `api/client.ts`.
2. `src/commands/products/on.ts` and `off.ts`, extending `LumeCommand`: `--account` and `--products` are required (oclif, exit 2), and `--products` takes commas. Both commands share their flags and steps in `src/products/`: they check the flags, then call the API once per product, one after the other. Each product done prints `<product> on|off for <account>`. The commands return `[{product, on}]`, which is what `--json` prints. At the first failure they stop.
3. The flags are trimmed and checked before anything is sent, with the client's generated zod schema (`TurnProductOnParams`). Any problem exits 2 as `cli.flag.invalid`, one line per problem, as `request.invalid` does:
   - `--account` that isn't a UUID: `--account: not an account id`
   - a blank product key: `--products: a product's key can't be blank`
   - an unknown product key: `--products: <product> isn't a product`
4. `output/errors.ts`: a sentence for `account.account.not_found` ("No account has that id. Check it with `lume accounts list`."). Map the API's `product` field to `--products`.
5. Tests: command tests with MSW for each command (the requests, the lines, `--json`, stopping at the first failure, each refusal and exit code, examples in help), plus rows in `errors.test.ts`.
6. Docs: `products.md` gets the checks made before sending, and says that under `--json` a failure prints only the problem. `output.md` gets `cli.flag.invalid`. `commands.md`'s code tree gets `products/`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- These were agreed in chat: the CLI checks `--account` and `--products` before sending, and a blank key is refused before sending. Without the checks, a typo'd id gets the API's 400 `request.malformed` ("couldn't accept"), and a blank key calls `…/products/`, which the API answers as an unknown route ("doesn't match the API"). Both sentences would be wrong. Under `--json`, a failure partway prints only the problem; the products already done aren't reported, and running it again is safe.
- Agreed in chat: checking `lume invite`'s flags the same way is a separate task, drafted as DRAFT-6.
- A single code, `cli.flag.invalid`, with one line per problem, instead of a code for each check. Under `--json` it reads `{"code": "cli.flag.invalid", "title": "<the lines>"}`.
- Each product key and the account are trimmed, so `--products "cellar, menu"` works, as invite trims its text.
- The client moves from 1.0.0 to 1.5.0. 1.4.1 lacks the products functions. The completeness test then wanted a sentence for `account.account.not_found`. The `version` check reads the upgrade as a minor bump.
- The API reports a bad product as `request.invalid` on the field `product`, which now maps to `--products`. With the checks before sending, only an API that has dropped a product the client knows can still answer that.
- `package.json` gives oclif a `products` topic description; otherwise `lume products --help` showed `off`'s.
- From the fresh review, agreed in chat: under `--json`, a flag oclif refuses (missing, unknown) used to write about 26 KB of its parse context, with local paths, to stdout. `LumeCommand.catch` now turns it into `{"code": "cli.flag.invalid", "title": "<oclif's message>"}` on stderr, exit 2; without `--json`, oclif's own output stays. This also fixes `lume invite --bogus --json`.
- Also from the review: `off` is checked against `TurnProductOffParams`, not `on`'s schema. The example in `commands.md` matches the code. The tests no longer check idempotency keys, which are the client's (`testing.md`).
- `test/api.ts` records each request's method and path. It reads bodies that may be empty, and it gains `noContent` for the 204 answers.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/4
<!-- SECTION:FINAL_SUMMARY:END -->
