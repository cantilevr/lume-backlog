---
id: DRAFT-6
title: 'lume invite: check its flags before sending'
status: Draft
assignee: []
created_date: '2026-12-04T20:51:12Z'
labels:
  - cli
dependencies: []
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`lume invite` sends every flag as typed and leaves every refusal to the API (lume-cli `docs/commands/invite.md`, "Flags are sent as typed"). The user prefers invalid values caught before a request is made. LUME-69 does that for `lume products on` and `off`: it checks `--account` and `--products` with the admin client's generated zod schemas, and refuses before sending with exit 2 and `cli.flag.invalid`, one `<flag>: <sentence>` line per problem.

Apply the same to `lume invite`, with the client's `InviteOwnerBody` schema and the sentences the doc already gives: email, names over 80 characters, language, and product keys. What can only the API know (a name required because the person or account is new, an invite in progress) stays the API's.

Project: lume-cli. Type: feature. Depends on LUME-69. Changes `invite.md`, whose "sent as typed" rule it reverses.
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
