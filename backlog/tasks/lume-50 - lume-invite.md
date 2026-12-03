---
id: LUME-50
title: lume invite
status: In Progress
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T12:04:00Z'
labels:
  - cli
milestone: m-0
dependencies:
  - LUME-49
type: feature
project: lume-cli
ordinal: 50000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-cli docs/commands/invite.md, patterns/commands.md, patterns/output.md, patterns/calling-the-api.md, patterns/testing.md; and, in lume-api, the products' keys as the `account.product` schema (account docs/modules/account/web.md, platform/web/openapi.md), on a branch without the `lume-` prefix so it does not move this task.

This task closes the slice. Check, in production: `lume invite` sends the invite email, naming the account, to a real inbox, in Portuguese and in English.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `lume invite --email --owner-name --language --account-name --products` invites as LUME-46 does and prints the sentence in docs/commands/invite.md, such as "Invited ana@casa.pt. Account ... (new). Products on: cellar, menu. The sign-in link was emailed."; `--json` prints the API's response
- [ ] #2 A refusal exits non-zero with the sentence for its code on stderr, saying what to do next; every code the admin client lists has the sentence patterns/output.md or the command doc gives, checked by a test; answers that work are faked with builders, as patterns/testing.md says
- [ ] #3 Running it again is safe, and `--help` shows the doc's examples
- [ ] #4 At a terminal and without `--json`, `lume invite` with no flags asks for each flag as docs/commands/invite.md says, and sends a blank name as none; when its input is not a terminal, or under `--json`, it never asks
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From docs/commands/invite.md and the patterns, as agreed with the user:

- Docs first: `patterns/commands.md` and `commands/invite.md` say when `lume invite` asks (only with none of its flags, at a terminal, without `--json`) and how (email checked before sending; names allowed blank; language a choice; products a multi-select of the client's `AccountProduct`). Field errors read `--<flag>: <lowercase>`, as `output.md` says, and `invite.md`'s and `products.md`'s tables follow, with `account.product.invalid` and `account.product.required` in place of `account.product.unknown`. `request.field.malformed`, `request.field.unknown` and `command.occurred_at.invalid` join the "couldn't accept" sentence; `client.api.unexpected` gets its own, exit 3.
- `api/client.ts` configures `@cantilevr/lume-api-admin-client` from the configuration, with the key in `X-Api-Key`; `LumeCommand.init` makes it `this.api`, replacing `this.apiConfig`.
- `output/errors.ts`: code to sentence, field to flag, and the exit code for each failure; `LumeCommand.catch` turns a `LumeApiError` into a `Failure` through it, adding `Trace: <id>`, and writes the problem to stderr under `--json`.
- `commands/invite.ts`: flags, then the questions when asked, then `inviteOwner`, then the sentence.
- Tests: command tests with `@oclif/test` and MSW, builders for the answers that work and a handler per refusal; prompts faked; one test that every code the admin client lists has a sentence.
- Dependencies: the admin client, `zod` (its peer), `@inquirer/prompts`; `msw` for the tests.
<!-- SECTION:PLAN:END -->
