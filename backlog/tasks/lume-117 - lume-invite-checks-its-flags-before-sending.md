---
id: LUME-117
title: lume invite checks its flags before sending
status: Done
assignee: []
created_date: '2026-12-04T20:51:12Z'
updated_date: '2026-12-08T19:00:00Z'
labels:
  - cli
milestone: m-0
dependencies:
  - LUME-69
type: feature
project: lume-cli
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume invite sends every flag as typed and leaves every refusal to the API (invite.md, "Flags are sent as typed"). The user wants invalid values caught before a request is made, as LUME-69 does for lume products on and off: the flags are checked with the admin client's InviteOwnerBody schema, and a flag that fails exits 2 with cli.flag.invalid and the sentence invite.md already gives, sending nothing. What only the API can know (a name required because the person or account is new, an invite in progress) stays the API's. invite.md's "sent as typed" rule is reversed.

Built from: lume-cli src/commands/invite.ts, src/invite/request.ts, src/products/request.ts; docs/commands/invite.md; doc-10
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 An invalid email, a name over 80 characters, an unknown language or an unknown product key exits 2 with its sentence, and nothing is sent
- [x] #2 A name left out for a new person or account is still refused by the API, with its sentence
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Built from lume-cli `docs/commands/invite.md`, `docs/commands/products.md`, `docs/patterns/*`, LUME-69 (`src/products/request.ts`) and lume-api's `invite-owner.md`. Lands after #6 (LUME-116), which also changes `invite.md` and `test/invite.test.ts`.

1. `src/invite/request.ts`: `inviteFrom` builds the request as now (text trimmed, blank names sent as none), then checks it with the admin client's `schemas.InviteOwnerBody` before it's returned. Any problem throws `Failure("cli.flag.invalid", 2, …)`, one line per problem, as `products on` does; nothing is sent.
2. Each zod issue becomes the API's code through the client's `codeOf`, the same lookup `questions.ts` uses for the email, and then its line through `output/errors.ts`: `<flag>: <sentence>`, the sentences `invite.md` already gives (`--email: not a valid address`, `--owner-name: over 80 characters`, `--language: must be pt or en`, `--products: billing isn't a product`, …). The issues inside `account` and `language` (unions with `null`) are opened up so every bad product key gets its own line, as in `products on`; one line per field, in the order of the flags table.
3. What only the API knows stays the API's: a name required for a new person or account, and an invite in progress.
4. Tests in `test/invite.test.ts`, own `describe` ("checked before sending"): each bad flag exits 2 with its line and sends nothing (MSW records no request); several at once; `--json` gives `{"code": "cli.flag.invalid", "title"}`. The "sent as typed" tests become these, and a missing name is still the API's refusal with its sentence.
5. Docs: `invite.md`'s "Flags are sent as typed" becomes the checks made before sending, with a table of what's found before sending, as `products.md` has. doc-10 doesn't say flags are sent as typed, so Docs to update is none so far.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Lands after #6 (LUME-116). The two touch different sections of `invite.md` and `test/invite.test.ts`, and a trial merge of both branches has no conflicts.
- The client's `codeOf` reports `account` and `person.language`, which are unions with `null`, as one `invalid_union` issue, and only its first inner problem. `request.ts` opens the unions itself (as `codeOf` does) so each bad product key, and the account's name, keep their own line and path, then asks `codeOf` for each one's code.
- `codeOf` calls a blank `--language` `language.required`, a code the API never sends: lume-api's `invite-owner.md` refuses a blank language as `language.invalid`. Agreed with the user: the check maps it to `language.invalid`, so it reads `--language: must be pt or en`, as the API's refusal did. Fixing `codeOf` in lume-api's mutator would remove the mapping; that's a draft for the user, not part of this PR.
- One line per field, as the API answers (`invite.md`): an email that's both malformed and over 254 characters gets only its first problem. Agreed with the user: the lines follow the flags table's order (the schema's own order puts `account` before `person`).
- Agreed with the user: `--email` left out, and no flags off a terminal, now exit 2 with `--email: required` and send nothing; under `--json` that's `{"code": "cli.flag.invalid", "title": "--email: required"}`.
- Agreed with the user: `--language` and each `--products` key are now trimmed before they're checked and sent, as `products on` does, so `--products "cellar, menu"` is accepted. Test: "sends a spaced language and spaced product keys trimmed".
- `fieldSentenceOf` in `output/errors.ts` is now exported, so the check names flags and words sentences the same way as the API's refusals.
- From the fresh review: `received` only records requests a handler answered, so the "sends nothing" checks gave `[]` even if a request went out. The "checked before sending" tests now install a recording handler for `POST /admin/invites`; removing the throw in `inviteFrom` fails 14 of them. `test/products.test.ts` has the same pattern and is left as it is: a possible draft for the user.
- From the fresh review: "gives a single line for an email both malformed and over 254 characters" tests one line per field (it fails with the raw issues). `invite.md`'s table of checks made before sending drops its Code column, since under `--json` the code is `cli.flag.invalid`, as in `products.md`.
- Agreed with the user: the email is checked with the schema's `zod.email()` as it is, so `lume invite` refuses some addresses the API would take, such as non-ASCII (`joão@casa.pt`, `ana@café.pt`) or IP-literal (`ana@[127.0.0.1]`) ones, as `--email: not a valid address`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/10
<!-- SECTION:FINAL_SUMMARY:END -->
