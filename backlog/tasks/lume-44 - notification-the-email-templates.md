---
id: LUME-44
title: 'notification: the email templates'
status: To Do
assignee: []
created_date: '2026-11-27T01:12:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-43
type: feature
project: lume-api
ordinal: 44000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/notification/emails.md; designs #email-sign-in, #email-invite

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 React Email templates for the sign-in and the invite email, in Portuguese and English, match their designs in lume-designs and use @cantilevr/lume-tokens' values
- [ ] #2 CI builds them in a Node step before `./gradlew check` and before the image, into the templates the API sends, as notification/emails.md says, and the Dockerfile copies them in; notification exists, so a test now fails when a module has no entry in Module or a base module's entry has no module
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
