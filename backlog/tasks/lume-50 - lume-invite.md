---
id: LUME-50
title: lume invite
status: To Do
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-03T12:02:43Z'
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
