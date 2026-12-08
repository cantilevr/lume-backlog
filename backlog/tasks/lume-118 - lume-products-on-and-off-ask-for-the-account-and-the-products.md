---
id: LUME-118
title: lume products on and off ask for the account and the products
status: Done
assignee: []
created_date: '2026-12-08T15:16:20Z'
updated_date: '2026-12-08T23:29:00Z'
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
- [x] #1 Run with no flags at a terminal, lume products on and off let you pick the account from a list you can search by name, showing each account's owners
- [x] #2 on offers only the products the account doesn't have, off only those it has; with none to offer it says so and sends nothing
- [x] #3 What you pick is turned on or off and printed as with flags
- [x] #4 With --json, or not at a terminal, a missing flag is still refused as before
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `--account` and `--products` stop being oclif-required. `productsFrom` refuses a missing one itself, as `cli.flag.invalid` (exit 2): `--account: required`, `--products: required`, listed with any other flag problem. A flag made optional is not a major in the version comparison.
- `on` and `off` check `this.isAsking()` (no flags, stdin and stderr a terminal, no `--json`); when asking, `src/products/questions.ts` gives the account and the products, otherwise `productsFrom(flags)` does. The send loop and what's printed stay as they are.
- `askForProducts(api, on | off)`, on stderr:
  - loads every account with `everyAccount` (`listAccounts`, 200 a page, to the end);
  - with none, says `No account yet. Invite one with \`lume invite\`.` on stderr, exits 0, sends nothing;
  - the account from `@inquirer/prompts`' `search`: each choice its name and its owners, matched by name or an owner's email, case ignored; `search` never wraps, so it stops at its ends;
  - the products offered: for `on`, the client's `AccountProduct`s the account doesn't have; for `off`, those it has; none ticked, `loop: false`, at least one to be ticked (`required: true`);
  - none to offer: `<name> has every product on.` / `<name> has no product on.` on stderr, exit 0, sends nothing.
- The products' multi-select is one function, `askWhichProducts`, which `lume invite` now uses too, so both lists behave alike and neither loops.
- Tests in `test/products.test.ts`, with the prompts mocked and stdin and stderr marked as a terminal, as `invite.test.ts` does.
- `docs/commands/products.md`: the refusals (`required`), a "When it asks" section, and the asking examples; `docs/patterns/commands.md`: `products/questions.ts` in the code tree; `docs/patterns/output.md`: no command has an oclif-required flag any more.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed with the user: the flags become optional and a missing one is refused by the tool, `--<flag>: required`, rather than kept oclif-required. Under `--json` the title is now `--account: required` rather than oclif's `Missing required flag account`.
- Agreed with the user: nothing to offer, and no account at all, say so on stderr and exit 0.
- Agreed with the user: the products multi-select needs at least one ticked (invite's still allows none).
- Agreed with the user: the account search matches the name or an owner's email.
- Asked by the user: the products list never loops, and is shared with invite's. `search` has no `loop` option; its source stops at the first and last choice.
- `off` offers the products the account has, in the client's `AccountProduct` order.
- Found in review: `search` writes the highlighted choice's line back as the term on Tab, so the term is also matched against the whole line (`Casa Ferreira — ana@casa.pt`); otherwise Tab emptied the list. An account with no owners reads as its name alone.
- Agreed with the user: `off` on an account whose products are all unknown to this lume-cli still says `<name> has no product on.`; products.md notes it.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/16
<!-- SECTION:FINAL_SUMMARY:END -->
