---
id: LUME-40
title: 'identity: people, memberships and links'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T11:16:35Z'
labels: []
milestone: m-0
dependencies:
  - LUME-84
type: feature
project: lume-api
ordinal: 40000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/identity/README.md, domain.md, application.md, persistence.md; patterns/authentication.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 IdentityApi.accountOwnedBy(email) returns the account the email owns, or none
- [ ] #2 IdentityApi.inviteOwner creates the person if new and their OWNER membership if missing, cancels any live link, creates a requested invite link and publishes SignInLinkRequested, in the caller's transaction
- [ ] #3 IdentityApi.issueLink issues a link with a new token, storing only its hash, issues an unused one again with a new token, and returns none for a cancelled one; IdentityApi.person returns name, email and language
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
