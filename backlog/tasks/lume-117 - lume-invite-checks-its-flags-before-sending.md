---
id: LUME-117
title: lume invite checks its flags before sending
status: To Do
assignee: []
created_date: '2026-12-04T20:51:12Z'
updated_date: '2026-12-08T15:16:29Z'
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
- [ ] #1 An invalid email, a name over 80 characters, an unknown language or an unknown product key exits 2 with its sentence, and nothing is sent
- [ ] #2 A name left out for a new person or account is still refused by the API, with its sentence
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
