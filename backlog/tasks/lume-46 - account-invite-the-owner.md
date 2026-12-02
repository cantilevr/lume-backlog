---
id: LUME-46
title: 'account: invite the owner'
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-02T22:23:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-45
type: feature
project: lume-api
ordinal: 46000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/account/use-cases/invite-owner.md, web.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 POST /admin/invites with a name, the owner's email, name and language, and products, creates the account and the owner if new, turns on the products and emails the owner
- [x] #2 Inviting the same email again creates nothing new, turns on any products given, and sends a new link that invalidates the previous one
- [x] #3 Its refusals answer with the codes in use-cases/invite-owner.md
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`POST /admin/invites` is lume-api's first controller and its first admin use case: `InviteOwner` finds or opens the account, turns the products on and has `identity` invite the owner, in one writing transaction. The admin endpoints move to a spec file of their own.

- **The controller**: `AdminAccountController` in `account`'s `adapter/web/`, `@Sends(InviteOwner.Command::class)`, `@Refuses` with the codes in `use-cases/invite-owner.md`. `InviteRequest(person: InvitePerson, account: InviteAccount?)`: `account` is optional (agreed in chat), a missing one meaning no name and no products. `Fields` builds `Email`, `PersonName` and `AccountName` when sent and not blank, `Language` (`pt` when left out; any other value, blank included, through `Language.of`, refusing `language.invalid`), and each product key as `account.products[i]`, `account.product.unknown` with `product`. It answers 201 with `InvitedResponse(account, created, products)`.
- **`Fields`**: in `platform/error/`, `field(name, build)` and `orThrow()`, turning each `InvalidValue` into a `FieldError`. `change` comes with the first `PATCH` (LUME-71).
- **The use case**: `InviteOwner`, `CommandUseCase<Command, Invited>`, not `ForAccount`, so not claimed. It asks `AccountReader.accountOwnedBy(email)` (`@OutsideAccount`, through `IdentityApi`); with none and no account name it refuses `account.name.required` (field `account.name`). Then `AccountStore.invite(owned ?: AccountId.new, command, expectsNew = owned == null)`.
- **The store**: `AccountStore.invite`, `@Transactional` with `@InAccount id`: locks `INVITE_EMAIL` on the email, asks `accountOwnedBy` again, and refuses `Conflict(account.invite.in_progress)` when it isn't what the run expected. A new account is `Account.open`ed, its products turned on and inserted; an existing one turns on the missing products and is saved with `update(account, now)`. Then `IdentityApi.inviteOwner(id, email, ownerName, language)` joins the transaction.
- **The repository**: `update(account, now)` inserts the product rows that aren't stored yet, with `turned_on_at` = `now`, and deletes those turned off; it writes the account's row, raising its version, only when its own columns changed (agreed in chat). `AccountErrors` gains `PRODUCT_UNKNOWN` and `INVITE_IN_PROGRESS`.
- **The admin spec** (agreed in chat): two springdoc groups, `public` (everything but `/admin/**`) committed as `openapi.json`, and `admin` (`/admin/**`) committed as `openapi-admin.json`. Admin operations name their permission under an `adminKey` scheme (`X-Api-Key` header), the others under `session`. `OpenApiTest` and `-PwriteOpenApi` cover both files; the release attaches both; `scripts/version.sh` runs oasdiff on each file and lume-api takes the larger bump, an admin file missing from the latest release counting as a change.
- **Tests**: use case tests, as the `AdminActor`: a new email opens the account with its products, creates the person and their `OWNER` membership, and the invite email is sent; inviting again creates nothing, turns on new products, keeps the old ones, and cancels the earlier link; the history rows; the 409, by calling `AccountStore.invite(expectsNew = true)` once another invite has opened the email's account. Web tests with the admin key: the 201 body, and each refusal code. Repository tests for `update`. `Fields` tests in `platform`. A `version.sh` check by hand, described here.
- **Docs**: `invite-owner.md` (`email.required` when blank, agreed in chat; `account` optional), `web.md`, `application.md`, `persistence.md`, `platform/error/errors.md`, `platform/web/openapi.md` and `patterns/testing.md` follow the code.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- This is lume-api's first controller. `Fields` is new, with `field` and `orThrow` only.
- The request fields refer to their value types' schemas (`email`, `language`, `identity.person.name`, `account.name`), so LUME-47's Zod schemas get the rules. `AccountName` and the front door's `PersonName` didn't have a `ValueSchema` yet; each now has one, declared as a bean by its module (`AccountValueSchemas`, `IdentityValueSchemas`), and `ValueCodesTest` checks their codes. A dotted schema name needs the full `#/components/schemas/...` ref: swagger reads a bare `account.name` as a relative file.
- `account` can't import `identity`'s internal `IdentityErrors`, so the front door's `PersonName` now carries `REQUIRED` and `TOO_LONG` for `@Refuses`.
- The spec customisers are springdoc's global ones (`GlobalOperationCustomizer`, `GlobalOpenApiCustomizer`) so they run for both groups. The scheme comes from the handler's mapped path (`/admin/` → `adminKey`), and each spec declares only the schemes its operations use. So `openapi.json` loses its unused `session` scheme until the first public endpoint. oasdiff reads that as a non-breaking change.
- The response declares `application/json`; springdoc's default was `*/*`.
- On `foundation/sign-in`, `invite-owner.md` already said `email.too_long` over 254 (I had read the `main` copy when planning). The only change needed was to add `email.required` for a blank email.
- `identity.magic_link` has no `account_id`, so a link's rows are recorded outside the account's history; the invite's history under the account is `account.account`, `account.account_product` and `identity.membership`.
- The 409 is tested by calling `AccountStore.invite(expectsNew = true)` for an email whose account another invite already opened. The lock itself isn't raced in a test.
- `update(account, now)` also writes the account's row when its details change (with a version check answering false), so LUME-71 doesn't have to add it; `AccountRepositoryTest` covers both paths.
- `version.sh` now takes `<latest tag> <latest specs dir> <spec>...`. Checked by hand with oasdiff 1.41.0 against v0.2.15's release: this branch is a minor bump (2 changes: the new admin file, and `openapi.json`'s `Permission` enum and schemes); no release gives `first`; identical files give a patch; an admin spec with its endpoint removed gives a major.
- Review fixes (a fresh-context `/code-review`, agreed in chat):
  - `Account` remembers the products turned on and off since it was loaded (`turnedOn`, `turnedOff`; `turnOff` is added for it), and `update` writes only those, so a product another writer turned on in between is kept. Every writer of an account's products loads it with `AccountRepository.lock` (`select ... for update`), so two of them wait for each other instead of inserting the same product twice.
  - Each spec's `Permission` enum lists only its group's: the admin spec's, the `AdminActor`'s permissions; the public spec's, every other. `openapi.json`'s enum is back to v0.2.15's.
  - `AdminCalls` in `platform/security/` holds the admin path and header, read by the spec groups, the scheme, and `identity`'s admin chain and key filter. The scheme is taken from the controller's and the method's mappings joined.
  - `version.sh` refuses fewer than 3 arguments, printing its usage.
  - `invite-owner.md` records the accepted case of a new email with neither name being refused one field at a time.
  - The review's finding that a null product key gives a 500 was wrong: Jackson 3's Kotlin module has strict null checks on by default, so it's a 400 `request.malformed` with `account.products[1]` as `request.field.malformed`, as `errors.md` says. A test now holds it.
  - `InviteOwnerTest` suppresses detekt's `LongParameterList`: its constructor takes 11 beans (agreed in chat).
- `HealthTest`'s "health answers DOWN when the database can't be reached" failed once locally with a 403 and passed on rerun. It calls a random management port on localhost with a plain HTTP client, so another process on the machine most likely answered; nothing here touches health. Not fixed in this pull request.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/27
<!-- SECTION:FINAL_SUMMARY:END -->
