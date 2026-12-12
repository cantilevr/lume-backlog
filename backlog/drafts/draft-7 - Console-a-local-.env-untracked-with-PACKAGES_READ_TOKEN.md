---
id: DRAFT-7
title: 'Console: a local .env, untracked, with PACKAGES_READ_TOKEN'
status: Draft
assignee: []
created_date: '2026-12-12T17:42:21Z'
updated_date: '2026-12-12T17:42:33Z'
labels:
  - console
dependencies: []
type: chore
project: lume-console
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
lume-console commits `.env`, holding only `VITE_API_URL=/api` (since LUME-57). The dev server, `vite preview` and so the end-to-end tests reach the API through that `/api` proxy (`docs/conventions.md`, Locally). A deploy sets its own `VITE_API_URL` in Cloudflare Pages, which wins over `.env`.

The user wants `PACKAGES_READ_TOKEN` in `.env` too, so it no longer has to be exported by hand. A token can't be committed, so `.env` is untracked and ignored, and `.env.example` is committed in its place, listing `VITE_API_URL=/api` and an empty `PACKAGES_READ_TOKEN`.

Two things depend on `.env` today, and change with it:
- **What reads the token.** Vite loads `.env` only into the client build, not into the shell. The token is read by `e2e/api-version.sh` (run by `pnpm e2e:up`) from the environment, by `docker login ghcr.io`, and, for `pnpm install`, from the developer's own `~/.npmrc` (README, Setup). Putting it in `.env` does nothing until something loads `.env` for them.
- **CI.** `check.yml` runs `pnpm build` in both jobs, and the e2e job tests that build through `vite preview`; both get `VITE_API_URL=/api` from the committed `.env`. With no `.env` in the checkout, the client has no API address and the end-to-end tests fail. CI already has the token as a secret.

Docs to update in lume-console: README (Setup), `docs/conventions.md` (Locally), `docs/patterns/testing.md` (how the token is given locally).

What to decide:
- what loads `PACKAGES_READ_TOKEN` from `.env`: `api-version.sh` sourcing it, `pnpm e2e:up` running under `node --env-file-if-exists=.env` or `dotenv-cli`; and whether `pnpm install` (`.npmrc` naming `${PACKAGES_READ_TOKEN}`) and `docker login` read it too, or stay as they are;
- how CI gets `VITE_API_URL`: `env: VITE_API_URL: /api` on the build steps of `check.yml`, or copying `.env.example` to `.env` before building;
- or, instead of untracking `.env`: keep it committed with `VITE_API_URL`, and put the token in `.env.local`, which Vite also loads and `.gitignore` already ignores (`*.local`), so CI is unchanged.

Type: chore, no change in behaviour.

Integration branch: chore/console-local-env
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A fresh clone tracks no .env, git ignores one, and .env.example lists VITE_API_URL=/api and an empty PACKAGES_READ_TOKEN
- [ ] #2 With .env copied from .env.example and the token filled in, pnpm e2e:up starts the services with no PACKAGES_READ_TOKEN exported in the shell
- [ ] #3 pnpm dev, and pnpm build then pnpm e2e, reach the local API through /api as before
- [ ] #4 Both CI jobs, check and e2e, pass on a checkout with no .env
- [ ] #5 The README tells a new developer to copy .env.example to .env and fill in the token
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
