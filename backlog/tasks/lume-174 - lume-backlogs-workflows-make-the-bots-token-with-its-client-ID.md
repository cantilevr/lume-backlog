---
id: LUME-174
title: lume-backlog's workflows make the bot's token with its client ID
status: Done
assignee: []
created_date: '2026-12-08T23:38:24Z'
updated_date: '2026-12-08T23:48:00Z'
labels: []
dependencies: []
type: chore
project: lume-backlog
ordinal: 149000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
`actions/create-github-app-token@v3` deprecates its `app-id` input in favour of `client-id`, and warns on every run that uses it (seen on the land milestone run of 2026-12-08); a later major drops it. Every workflow that makes a token as cantilevr-lume-bot passes `app-id: ${{ secrets.LUME_BOT_APP_ID }}`. The bot's client ID (public, from `GET /apps/cantilevr-lume-bot`) goes in a `LUME_BOT_CLIENT_ID` secret in each repo that holds `LUME_BOT_APP_ID`, set before these tasks merge; `LUME_BOT_APP_ID` is deleted once all three are in `main`.

Built from: lume-backlog .github/workflows/task-status.yml, send-task-status.yml, land-milestone.yml
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 task status, send task status and land milestone make their token without the `app-id` deprecation warning
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `task-status.yml` (three tokens), `land-milestone.yml` and `send-task-status.yml` pass `client-id: ${{ secrets.LUME_BOT_CLIENT_ID }}` in place of `app-id: ${{ secrets.LUME_BOT_APP_ID }}`.
- `send-task-status.yml`'s `workflow_call` requires `LUME_BOT_CLIENT_ID` in place of `LUME_BOT_APP_ID`. Every code repo calls it with `secrets: inherit`, so each must hold `LUME_BOT_CLIENT_ID` before this merges.
- No lume-backlog document names the secret; lume-infra's README does, and LUME-176 changes it.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- The client ID is public (`GET /apps/cantilevr-lume-bot` gives `client_id`). The `LUME_BOT_CLIENT_ID` secret is set by the user in lume-api, lume-cli, lume-console, lume-designs, lume-tokens, lume-infra and lume-backlog before this merges; `LUME_BOT_APP_ID` is deleted once LUME-174, LUME-175 and LUME-176 are in `main`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-backlog/pull/23
<!-- SECTION:FINAL_SUMMARY:END -->
