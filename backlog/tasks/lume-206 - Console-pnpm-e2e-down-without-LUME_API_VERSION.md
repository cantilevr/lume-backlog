---
id: LUME-206
title: 'Console: pnpm e2e:down without LUME_API_VERSION'
status: To Do
assignee: []
created_date: '2026-12-14T22:28:40Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-console's `pnpm e2e:down` runs `docker compose -f e2e/compose.yaml down -v`, and fails before stopping anything: `required variable LUME_API_VERSION is missing a value`. `e2e/compose.yaml` requires `LUME_API_VERSION` for the API's image, which `pnpm e2e:up` sets on its command line from `e2e/api-version.sh`, but `down` never sets it. Today the services stop only with `LUME_API_VERSION=<anything> pnpm e2e:down`. Found while running LUME-205's end-to-end tests.

Stopping and removing the containers doesn't need the image's version, so `e2e:down` can give a placeholder when none is set: `LUME_API_VERSION=${LUME_API_VERSION:-unused} docker compose -f e2e/compose.yaml down -v`. Putting the version in `.env.local` wouldn't help: `e2e:down` doesn't load it, Compose reads only `.env`, and `e2e:up` always takes the latest version from GHCR.

Docs to update in lume-console: `docs/patterns/testing.md` (`pnpm e2e:down`), if it says more than that it stops the services.

Type: chore, no change in behaviour.

Integration branch: chore/console-e2e-down
<!-- SECTION:DESCRIPTION:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 With no LUME_API_VERSION set, pnpm e2e:down stops the end-to-end services and drops their data
- [ ] #2 pnpm e2e:up then pnpm e2e run as before
<!-- AC:END -->
