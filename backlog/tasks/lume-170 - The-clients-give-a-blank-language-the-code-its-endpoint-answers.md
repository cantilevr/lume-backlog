---
id: LUME-170
title: The clients give a blank language the code its endpoint answers
status: In Review
assignee: []
created_date: '2026-12-08T20:35:42Z'
updated_date: '2026-12-08T20:47:00Z'
labels:
  - cli
dependencies: []
type: bug
project: lume-api
ordinal: 145000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The clients' shared mutator (`clients/mutator/src/code-of.ts`) turns a blank `language` into `language.required` wherever it appears. That is what `change-my-language` answers (docs/modules/identity/use-cases/change-my-language.md, a required language), but `invite-owner` answers `language.invalid` for a blank `person.language` (docs/modules/account/use-cases/invite-owner.md: a language left out is Portuguese, a blank one is refused). So a client checking `InviteOwnerBody` before sending reports a code the API never gives there; lume-cli maps it back by hand in `src/invite/request.ts` (LUME-117). Found in LUME-117 (lume-cli PR #10).

Built from: lume-api clients/mutator/src/code-of.ts, clients/test/mutator.test.ts; docs/modules/account/use-cases/invite-owner.md; docs/modules/identity/use-cases/change-my-language.md

Integration branch: bug/blank-language-code
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 The admin client's check of InviteOwnerBody gives a blank person.language language.invalid, as invite-owner answers
- [ ] #2 A blank language where the endpoint requires one, as in change-my-language, still gives language.required
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The API decides a blank language per endpoint: `Language.of` refuses blank with `language.required`, which change-my-language answers, while invite-owner's controller (`AdminAccountController.languageOf`) treats a blank optional `person.language` as `language.invalid`. Both bodies have `language` optional in the spec (change-me's is a `Change`, left out is no change), so whether a field is optional can't tell them apart. What does tell them apart is each operation's refusal codes (`@Refuses`, in the spec as the `default` response's `code` enum, and in each client as `refusalsOf`): invite-owner lists `language.invalid` but not `language.required`, change-me lists both.

The general rule: `codeOf` gives a field's `required` code only where its endpoint answers it; where the endpoint doesn't, and answers the field's `invalid` code, it gives that.

- `clients/mutator/src/code-of.ts`: `codeLookup` also takes `refusalsOf`, finds each body schema's operation from its name (`InviteOwnerBody` is `inviteOwner`, the inverse of how `extras.ts` names `fieldsOf`), and applies the rule.
- `admin-client/src/index.ts` and `api-client/src/index.ts` pass their `refusalsOf`.
- Tests in `clients/test/mutator.test.ts`: a blank `person.language` in `InviteOwnerBody` gives `language.invalid`; a blank `language` in `ChangeMeBody` gives `language.required`.
- `docs/modules/platform/web/openapi.md`, The clients: `codeOf`'s rule.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The rule the task suggested, blank is invalid for an optional field and required for a required one, doesn't fit the spec: `language` is optional in both `InviteOwnerBody` and `ChangeMeBody`, and invite-owner's other optional fields (`person.name`, `account.name`) rightly give `required` when blank, since the API answers those. The endpoint's own refusal codes are what tell the cases apart, so the rule reads them.
- The rule applies only to `required`, and falls back to `invalid` only where the endpoint answers it; a field whose endpoint answers neither keeps `required`, as before.
- The body's operation is its schema name without `Body`, first letter lowercased: the inverse of how `extras.ts` names `fieldsOf`, so no new export is needed.
- Once this is published, lume-cli can drop its hand mapping in `src/invite/request.ts` (LUME-171).
<!-- SECTION:NOTES:END -->
