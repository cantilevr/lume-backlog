---
id: LUME-50
title: lume invite
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T13:22:00Z'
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
- [x] #1 `lume invite --email --owner-name --language --account-name --products` invites as LUME-46 does and prints the sentence in docs/commands/invite.md, such as "Invited ana@casa.pt. Account ... (new). Products on: cellar, menu. The sign-in link was emailed."; `--json` prints the API's response
- [x] #2 A refusal exits non-zero with the sentence for its code on stderr, saying what to do next; every code the admin client lists has the sentence patterns/output.md or the command doc gives, checked by a test; answers that work are faked with builders, as patterns/testing.md says
- [x] #3 Running it again is safe, and `--help` shows the doc's examples
- [x] #4 At a terminal and without `--json`, `lume invite` with no flags asks for each flag as docs/commands/invite.md says, and sends a blank name as none; when its input is not a terminal, or under `--json`, it never asks
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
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

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The prompts live in `src/invite/questions.ts` and the request, from flags or answers, in `src/invite/request.ts`; `LumeCommand.isAsking()` decides whether to ask. `commands.md`'s tree follows.
- Flags are sent as typed, and every refusal is the API's (agreed with the user): `--language` and `--products` are asserted to the client's `Language` and `AccountProduct` types in `invite/request.ts`, and a missing `--email` is sent blank. Only the prompts check before sending: the email, and the names' length.
- `account.product.required` is new (lume-api#31: a blank key, by the value-type rules), with the sentence "a product's key can't be blank".
- `LumeApiError` doesn't keep the problem's `title` or its raw body, so a code the tool doesn't know prints "The API refused it with `<code>`, which this lume-cli doesn't know. Upgrade it", and `--json` writes `{"status", "code", "params", "errors"}`. `output.md` says so: to confirm with the user.
- `calling-the-api.md` described retries before LUME-48 (3 attempts, retrying a 429); it now says the client's defaults: 5 attempts, never on a 429.
- `mutator`'s `configure` resets every setting it isn't given, so the tests wrap it to turn retries off, rather than configuring once.
- pnpm 12 wrote `pnpm-workspace.yaml` with `minimumReleaseAgeExclude: @cantilevr/lume-api-admin-client@1.0.0`: the version was minutes old. It's our own package, so the exclusion stays, as lume-designs' does for lume-tokens (LUME-8).
- The workflows now read `@cantilevr` packages from GitHub Packages with `PACKAGES_READ_TOKEN` (the secret already existed), as lume-console's do: `check` (install, and installing the packed tool), `version` and `release`. `conventions.md` says so.
- Review fixes (a fresh-context review, then agreed with the user):
  - The questions go to stderr, not Inquirer's default stdout, and the command asks only when stdin and stderr are both terminals, so `lume invite > out.txt` keeps only the result.
  - Ctrl-C while asking exits 130 and prints nothing; `output.md`'s exit codes gain the row. Inquirer's `ExitPromptError` is recognised by its name, as `@inquirer/prompts` doesn't export it.
  - `--language ""` is sent as typed, so the API refuses it, rather than dropped.
  - A field code the tool doesn't know gets the upgrade sentence, and the code is in backticks as `output.md` gives it; a field no flag sends keeps the API's name.
  - Docs that had drifted: `testing.md` (`captureOutput`, and the output tests that now exist), `commands.md` (`this.api` made on first use, `catch`'s scope, `failure.ts`), `output.md`'s `--json` paragraph, `invite.md` (trimmed text, questions on stderr).
  - Left as they are, by the user's choice: the sentence functions' unused parameters, and `AdminClient`'s `typeof inviteOwner`.
- MSW 3 names the unhandled-request option `onUnhandledFrame`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/3
<!-- SECTION:FINAL_SUMMARY:END -->
