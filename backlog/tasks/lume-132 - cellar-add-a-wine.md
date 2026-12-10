---
id: LUME-132
title: 'cellar: add a wine'
status: Done
assignee: []
created_date: '2026-12-08T15:25:25Z'
updated_date: '2026-12-10T09:52:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-131
type: feature
project: lume-api
ordinal: 107000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1 of Cellar: Catalogue, Add a wine, and list them.

Built from `use-cases/add-wine.md` and cellar `web.md`. Builds `AddWine`, `WineController`'s `POST`, `AddWineRequest`, `OfferRequest`, `WineResponse`, `OfferResponse`, `WineView`, `OfferView`, `WineStore`, with `add`, `WineAdded` and `CellarValueSchemas`. `WineAdded` has no `Subject` yet.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 `POST /accounts/{accountId}/cellar/wines` makes a draft, its facts and listing in one transaction, and answers it. `sheetUrl` and the photo's URL are `null` until slices 4 and 5.
- [x] #2 Each refusal in add-wine.md is answered on its field: `producer`, `offers[2].price` and the rest. The spec has the cellar value schemas, with their codes.
- [x] #3 With Cellar off it's refused with `product.off`, and without `cellar:wines:add` with `access.denied`.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from `use-cases/add-wine.md`, cellar `web.md` and `application.md`.

- **`WineRecord` gets the account's languages** (agreed): `{wine, listing, languages}`, so `WineView.from(record, sheetUrl)` works out `missing`, whose `name` counts only a text in one of the account's languages. `WineStore` already reads them for `ListingApi`; `WineReader.get` reads them with `AccountApi.get` in its read-only transaction.
- **`WineListing`** is built from `ListingDetails` or `NewListing` and the languages: `named` when the name has a text in one of them, the offers' quantity and units.
- **`WineAdded`**, an `AccountEvent` in `cellar/events/` (a `@NamedInterface("events")`), with the wine's id and no `subject` yet.
- **`WineStore.add(account, facts, listing)`**, in one transaction: the account's languages with `AccountApi.get`, `WineOffers.check`, `ListingApi.create`, `Wine.add` with the listing's id, `insert`, then `WineAdded`.
- **`AddWine`**, `cellar:wines:add`, `Command(account, facts, listing: NewListing) : Command<WineView>, ForAccount`. It puts `listing`'s refusals on the request's own fields, so `description` becomes `notes`, and answers `WineView.from(record, sheetUrl = null)`: the sheet comes with LUME-155, the photo's URL with LUME-153 (`listing`'s, `null` until then).
- **`WineView`, `OfferView`** in `application/view/`, `volumeMl` from the offer's quantity in ML.
- **Web:** `WineController`'s `POST /accounts/{accountId}/cellar/wines`, 201, with `@Sends` and `@Refuses` listing add-wine.md's codes (`listing`'s from `ListingCodes`). `AddWineRequest` and `NewOfferRequest` (web.md names the added wine's offers `NewOfferRequest`, which has no `id`; the task's description says `OfferRequest`, which comes with changing a wine). `WineResponse`, `OfferResponse`. `Fields` builds the facts and the listing, collecting every refusal: `producer`, `region`, `grapes[i]` then `grapes`, `vintage` with the clock's year, `alcohol`, the keys of `name`, `notes` and `offers[i].label` as languages (`language.invalid` on `name.<key>`), their texts with `listing`'s `TranslatedText`, and `offers[i].volumeMl` as `Quantity(ML)`. `price` is `Money`, referring to `money`.
- **`CellarValueSchemas`:** `cellar.producer`, `cellar.region`, `cellar.grape` (`maxLength` 120), `cellar.vintage` (`minimum` 1800, `x-codes` `too_small`: `cellar.vintage.invalid`), `cellar.alcohol` (`minimum` 0, `maximum` 250, `x-codes` `too_small` and `too_large`: `cellar.alcohol.invalid`). The request's other fields refer to `listing`'s schemas and `money`. `openapi.json` regenerated.
- **Tests:** `AddWineTest` (the draft, its facts, listing and `missing`, `WineAdded` stored, logged under `cellar:wines:add`, `listing`'s refusals on `notes` and `offers[i]`, the collation's duplicate grapes, Cellar off, no permission), `AddWineWebTest` (201 and the response, each refusal on its field, a version and an offer's id unknown), `ValueCodesTest` (the cellar schemas against the domain's codes), `WineReaderTest` (the languages on the record).
- **Docs:** cellar `application.md` (`WineRecord`, `WineListing`'s mapping), `add-wine.md`'s flow, `testing.md` if the fixtures change, and `platform/web/openapi.md`'s value-type table.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: the account's languages go on `WineRecord`, so `WineView.from(record, sheetUrl)` can work out `missing`. `WineReader.get` now reads them too.
- `NewOfferRequest`, as web.md names it, not the task's `OfferRequest`, which keeps its `id` for changing a wine.
- `ListingFields.onRequest` puts `listing`'s refusals on the request's own fields (`description` to `notes`). `ChangeWine` will use it too.
- Agreed: `listing` checks units, prices, the number of offers, offers alike and unused languages inside the store's transaction, so those refusals come only once the form's own pass. `add-wine.md` now says so.
- `WineForm` answers refusals in the request's field order. It checks the grapes' count and duplicates over the grapes that passed on their own, and length-checks a text's other languages even when one key isn't a language.
- A blank key in a translated text is `language.invalid`, on `name.` (the field and the empty key).
- Agreed: detekt's `ReturnCount` no longer counts guard clauses (`excludeGuardClauses: true`). `conventions.md` says so.
- Found in a fresh review, agreed: a retry with the same `Idempotency-Key` answered 409 `command.already_done` for any wine with a text, because the stored `WineView` didn't read back. `JsonConfig` now writes and reads a `Language` map key as `"pt"`, and `listing`'s front-door `TranslatedText` drops its `languages` getter, which was written out and refused as an unknown field on the way back. `platform/web/json.md` says so. Every later wine command needed this too.
- `MoneySchemas`, a `ModelConverter` beside `TranslatedTextSchemas`, writes a `Money` field as a `$ref` to `money`, so springdoc no longer adds a stray `Money` schema. `openapi.md` says so.
- Agreed: `cellar.grape` has `minLength: 1`, so the client catches an empty grape before sending. web.md and `openapi.md` say so.
- Agreed: tests follow `patterns/testing.md`. Each condition the store decides is in `AddWineTest`. `AddWineWebTest` keeps one test per field `WineForm` builds, one `listing` refusal on its request field, and the request's shape.
- `status` and `missing` are plain strings in the spec, as web.md has them, not enums.
- The cellar value schemas appear in `openapi-admin.json` too, as every value schema does.
- The generated client's `fieldsOf` doesn't map `name`, `notes` or `offers[].label` yet. Maps are LUME-134's job.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/70
<!-- SECTION:FINAL_SUMMARY:END -->
