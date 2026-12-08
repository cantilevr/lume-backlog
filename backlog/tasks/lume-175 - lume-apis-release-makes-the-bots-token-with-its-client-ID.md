---
id: LUME-175
title: lume-api's release makes the bot's token with its client ID
status: Done
assignee: []
created_date: '2026-12-08T23:38:27Z'
updated_date: '2026-12-08T23:48:00Z'
labels: []
dependencies: []
type: chore
project: lume-api
ordinal: 150000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`actions/create-github-app-token@v3` deprecates its `app-id` input in favour of `client-id`, and warns on every run that uses it (seen on the land milestone run of 2026-12-08); a later major drops it. Every workflow that makes a token as cantilevr-lume-bot passes `app-id: ${{ secrets.LUME_BOT_APP_ID }}`. The bot's client ID (public, from `GET /apps/cantilevr-lume-bot`) goes in a `LUME_BOT_CLIENT_ID` secret in each repo that holds `LUME_BOT_APP_ID`, set before these tasks merge; `LUME_BOT_APP_ID` is deleted once all three are in `main`.

Built from: lume-api .github/workflows/release.yml

Integration branch: chore/app-client-id
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The release workflow makes its token without the `app-id` deprecation warning
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `release.yml`'s token for the version commit in lume-infra passes `client-id: ${{ secrets.LUME_BOT_CLIENT_ID }}` in place of `app-id: ${{ secrets.LUME_BOT_APP_ID }}`.
- No lume-api doc names the secret.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The client ID is public (`GET /apps/cantilevr-lume-bot`). The user sets `LUME_BOT_CLIENT_ID` in this repo before this merges; `LUME_BOT_APP_ID` is deleted once LUME-174, LUME-175 and LUME-176 are in `main`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/58
<!-- SECTION:FINAL_SUMMARY:END -->
