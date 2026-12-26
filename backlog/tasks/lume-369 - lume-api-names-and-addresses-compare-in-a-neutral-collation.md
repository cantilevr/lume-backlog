---
id: LUME-369
title: 'lume-api: names and addresses compare in a neutral collation'
status: In Progress
assignee: []
created_date: '2026-12-21T15:10:00Z'
updated_date: '2026-12-26T02:59:00Z'
labels: []
dependencies: []
type: chore
project: lume-api
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`cellar` and `account` compare and sort text in a collation named for Portugal, `cellar.pt_primary` and `account.pt_primary` (`pt-u-ks-level1`: case and accents ignored). Unicode's collation data has no Portuguese tailoring, so it behaves exactly as the neutral root locale, `und-u-ks-level1`, which is also what the domain's `folded()` does. The name says a market the behaviour doesn't have; a module reused for another market would carry it.

Rename both to a neutral collation, `cellar.primary` and `account.primary` on `und-u-ks-level1`, in new migrations (the old ones are released): create it, rebuild what uses it (`cellar`'s `wine_list_order`, `wine_grape_grape_key` and `wine_same`; `account`'s `account_by_name`) and drop the old one. `JooqWineRepository` and `JooqAccountRepository` name the new one; jOOQ is regenerated. No behaviour changes.

Out of scope: a market whose alphabet sorts differently (Spanish "ñ", Swedish "å", German "ß"). That needs a collation per market, and waits for such a market.

Integration branch: chore/neutral-collation

Docs to update: lume-api `docs/`, every mention of `pt_primary` (cellar's persistence, domain, application, web, testing and use cases; account's persistence and List accounts; platform's paging; shared's values).
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 No collation named for a market is left in the database or the code
- [ ] #2 The wines' list, its filters and suggestions, the grapes' duplicate check, the same wine's lookup and the accounts' list sort and compare as before
- [ ] #3 Each index that used the old collation is rebuilt on the new one and still serves its query
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `cellar` V4 and `account` V5 create `cellar.primary` and `account.primary` (`und-u-ks-level1`, nondeterministic), rebuild `wine_list_order`, `wine_same`, `wine_grape_grape_key` and `account_by_name` on them under the same names, and drop the `pt_primary` ones, each migration in one transaction.
- `JooqWineRepository` and `JooqAccountRepository` name the new collations; the jOOQ classes are regenerated.
- `ListMyAccounts` sorts with Java's root collator instead of the `pt` one, so criterion #1 holds for the code too (agreed with Diogo).
- Tests: no collation in the database has a market's locale; the wine list's and the accounts list's own queries are explained and read their index in order; `wine_same` is on the new collation. The existing order, filter, suggestion and duplicate tests stay as they are.
- Docs: every mention of `pt_primary`, and of names comparing "as Portuguese does".
<!-- SECTION:PLAN:END -->
