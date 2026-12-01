---
id: LUME-37
title: CI and publishing
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T23:18:00Z'
labels:
  - cli
milestone: m-0
dependencies:
  - LUME-36
type: chore
project: lume-cli
ordinal: 37000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: doc-6 Versions, First versions; lume-cli docs/conventions.md CI
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Every PR runs format, lint, types, tests and commitlint, and shows the next version: the larger of the manifest comparison's bump and the admin client's, when the PR upgrades it, and at least a patch; 0.1.0 when there is no release
- [x] #2 A merge into the integration branch publishes @cantilevr/lume-cli to GitHub Packages and stores the manifest on its release; `npm i -g @cantilevr/lume-cli` then `lume --help` works; a push to main never releases
- [x] #3 A PR template with "Plan", "Implementation notes" and "Docs to update"; Renovate's weekly group, with `LUME-0:` commits, passing `renovate-config-validator`; task status through LUME-4
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Modelled on lume-tokens' CI (commitlint, release, version comment, Renovate) and lume-api's (a file compared with the one stored on the latest release).

- `check.yml`, on every pull request and on pushes to `main`: build, format check, lint, type check, tests; then `npm pack`, `npm i -g` the tarball and `lume --help`, so the packaged tool is tried on every pull request.
- `commitlint.yml`, `commitlint.config.mjs` and `.githooks/commit-msg`, copied from lume-tokens: the pull request's commits and its title.
- `oclif` as a dev dependency, so `oclif manifest` writes `oclif.manifest.json`.
- `scripts/version.ts`, run by Node 24 directly, linted and type-checked with the rest. Given the new manifest and package.json, and the latest release's tag, manifest and package.json, it prints `version`, `bump` and `reason`:
  - no release: 0.1.0;
  - the manifest's bump: a name removed (a command, a command's alias, a flag, a flag's alias or short form), or a flag now required (including a new required flag) is major; a name added is minor; otherwise patch;
  - the admin client's bump: `@cantilevr/lume-api-admin-client` in package.json against the latest release tag's, major or minor by which part changed, none when unchanged or absent;
  - the larger of the two, at least a patch.
- `version.yml`, on pull requests whose base isn't `main`: build, write the manifest, download the latest release's manifest and package.json, run the script, and keep one comment on the pull request with the next version.
- `release.yml`, on a pull request merged into a base other than `main`: the same version, then, unless that version is already published, `npm pkg set version`, build, manifest, `pnpm publish` to GitHub Packages, and `gh release create v<version>` with `oclif.manifest.json` and `package.json` attached. A push to `main` runs no release.
- `.github/pull_request_template.md` with "Plan", "Implementation notes", "Acceptance criteria" and "Docs to update"; `renovate.json` (weekly minor and patch group, `LUME-0:` prefix) and `renovate-config.yml` running `renovate-config-validator --strict`. `report-task-status.yml` is already here from LUME-36.
- No unit tests for the version script (tooling); its rules are checked on this pull request and the next.
- `docs/conventions.md` CI updated to match.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `oclif` is pinned to 6.0.15: pnpm's minimum release age refuses 6.0.17, published today, and an exception in `pnpm-workspace.yaml` wasn't worth it. Renovate moves it on.
- The admin client is compared with the `package.json` stored on the latest release, not the pull request's base, so the pull request and the release compare against the same thing the manifest is. Each release attaches `package.json` next to `oclif.manifest.json`. It isn't a dependency yet, so it gives no bump until it is.
- `.github/actions/version` builds, writes the manifest, downloads the latest release's two files and runs `scripts/version.ts`; `version.yml` and `release.yml` both use it. The release writes the manifest again after setting the version, so the published one carries it.
- `scripts/version.ts` runs on Node 24 directly (type stripping) and is linted and type-checked with the rest (`tsconfig.json` includes `scripts`). It has no unit tests, as agreed: it's tooling.
- ESLint's `allowDefaultProject` takes `*.mjs`, for `commitlint.config.mjs`.
- `version.yml` doesn't run on pull requests into `main` (Renovate's): they release nothing.
- `check` installs the packed tarball globally and runs `lume --help`, so the installed tool is tried on every pull request without the registry.
- `README.md` has a Setup section: the hook, no local `oclif.manifest.json`, and both `.npmrc` lines for installing.
- From review:
  - oclif reads a local `oclif.manifest.json` in place of `dist/commands` when its version matches `package.json`'s (both 0.0.0 locally), so a stale one hides new commands, in `bin/run.js` and in `@oclif/test`. Only CI writes it; `README.md` and `conventions.md` say so.
  - The manifest comparison counts every name a user types: command aliases (hidden ones too), flag aliases, short flags and their aliases. Reasons name commands as typed (`products on`, not `products:on`).
  - Publishing skips a version already on the registry, so when `gh release create` fails after a publish, re-running the job finishes the release instead of every later merge failing.
  - `release.yml` builds before publishing, instead of relying on the version action's build.
  - Left as they are: three or more merges within one release run can drop the middle run (GitHub keeps one pending run per concurrency group; its changes still reach the next version); any `gh release view` error reads as "no release" (publishing then fails loudly); and `check` and `version` don't authenticate to GitHub Packages, which the task that adds `@cantilevr/lume-api-admin-client` as a dependency will need (registry and scope on `setup-node`, `packages: read`, `NODE_AUTH_TOKEN`, and the package's repo access).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/2
<!-- SECTION:FINAL_SUMMARY:END -->
