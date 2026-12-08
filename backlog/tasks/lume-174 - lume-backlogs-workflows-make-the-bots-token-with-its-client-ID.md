---
id: LUME-174
title: lume-backlog's workflows make the bot's token with its client ID
status: To Do
assignee: []
created_date: '2026-12-08T23:38:24Z'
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
- [ ] #1 task status, send task status and land milestone make their token without the `app-id` deprecation warning
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
