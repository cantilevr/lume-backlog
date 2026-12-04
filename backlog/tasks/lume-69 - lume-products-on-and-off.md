---
id: LUME-69
title: lume products on and off
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-04T20:50:00Z'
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
- [ ] #1 `lume products on` and `off` with an account and products turn them on and off, safe to retry, with `--json`
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from lume-cli `docs/commands/products.md`, `docs/patterns/*`, and lume-api's `turn-product-on.md` and `turn-product-off.md`.

1. Upgrade `@cantilevr/lume-api-admin-client` from 1.0.0 to 1.5.0, the first version with `turnProductOn` and `turnProductOff` (and the `account.account.not_found` code). Add both functions to `api/client.ts`.
2. `src/commands/products/on.ts` and `off.ts`, extending `LumeCommand`: `--account` and `--products` are required (oclif, exit 2), and `--products` takes commas. Both commands share their flags and steps in `src/products/`: they check the flags, then call the API once per product, one after the other. Each product done prints `<product> on|off for <account>`. The commands return `[{product, on}]`, which is what `--json` prints. At the first failure they stop.
3. The flags are checked before anything is sent, with the client's generated zod schema (`TurnProductOnParams`). A failure exits 2 as a `cli.` failure:
   - `--account` that isn't a UUID: `--account: not an account id` (`cli.account.invalid`)
   - a blank product key: `--products: a product's key can't be blank` (`cli.product.required`)
   - an unknown product key: `--products: <product> isn't a product` (`cli.product.invalid`)
4. `output/errors.ts`: a sentence for `account.account.not_found` ("No account has that id. Check it with `lume accounts list`."). Map the API's `product` field to `--products`.
5. Tests: command tests with MSW for each command (the requests, the lines, `--json`, stopping at the first failure, each refusal and exit code, examples in help), plus rows in `errors.test.ts`.
6. Docs: `products.md` gets the checks made before sending, and says that under `--json` a failure prints only the problem. `output.md` gets the new `cli.` codes. The README's command list stays as it is.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- These were agreed in chat: the CLI checks `--account` and `--products` before sending, and a blank key is refused before sending. Without the checks, a typo'd id gets the API's 400 `request.malformed` ("couldn't accept"), and a blank key calls `…/products/`, which the API answers as an unknown route ("doesn't match the API"). Both sentences would be wrong. Under `--json`, a failure partway prints only the problem; the products already done aren't reported, and running it again is safe.
<!-- SECTION:NOTES:END -->
