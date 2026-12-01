---
id: LUME-36
title: The tool and its lint rules
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-01T22:03:00Z'
labels:
  - cli
milestone: m-0
dependencies:
  - LUME-4
type: chore
project: lume-cli
ordinal: 36000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 0: Everything deploys, empty.

Built from: lume-cli docs/conventions.md, patterns/commands.md, patterns/configuration.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 An oclif tool `lume` whose commands extend LumeCommand, reading LUME_API_KEY and LUME_API_URL as docs/patterns/configuration.md says
- [x] #2 A missing LUME_API_KEY exits 2 with "Set LUME_API_KEY to the admin key." before calling anything, tested with a test-only command until LUME-50
- [x] #3 Each rule in docs/conventions.md "Rules lint enforces" fails on a violation
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
- `package.json`: `@cantilevr/lume-cli`, ESM, Node 24, pnpm; bin `lume`; oclif 5 finding commands in `dist/commands`; `pnpm check` runs the format check, lint, the type check and the tests. Built with `tsc` to `dist/`. Publishing is LUME-37.
- Imports across folders use Node's subpath imports, `#/...`, mapped in `package.json`'s `imports`, so the built tool, oclif and the tests all resolve them without a path-rewriting tool. `docs/conventions.md` changes `@/` to `#/`, agreed with you.
- `src/api/config.ts` reads `LUME_API_KEY` and `LUME_API_URL`, with production, `https://api.lumeserve.com`, built in. An empty or blank value counts as unset, and a trailing `/` is ignored when telling production apart. A missing key is a `Failure` with code `cli.api_key.missing`, exit 2.
- `src/lume-command.ts`: `LumeCommand`, abstract, `enableJsonFlag`. `init` reads the configuration before any command runs, writes `Using <address>` to stderr when it isn't production, and gives it to commands as `this.apiConfig`; LUME-50 turns it into `this.api` with `api/client.ts`. `catch` turns a `Failure` into its sentence on stderr, or `{"code", "title"}` under `--json`, and exits with its code; anything else goes to oclif as it is until LUME-50's `output/errors.ts`.
- AC #2 is tested with a `Probe` command defined in the test file and run with `@oclif/test`'s `captureOutput`, so nothing test-only ships.
- ESLint (typescript-eslint, typed) and Prettier (defaults, 100 characters):
  - "Rules lint enforces": two rules in a local plugin (`extends LumeCommand`; a `description` and at least one example), and `no-console`, `no-restricted-properties` (`process.exit`) and `no-restricted-globals` (`fetch`) on `src/commands/**`.
  - The Code style table's lint rows: `simple-import-sort`, `import/no-default-export` except in `src/commands/**`, `consistent-type-definitions: type`, no `enum`, `no-explicit-any`, `no-non-null-assertion`, `switch-exhaustiveness-check`, `promise/prefer-await-to-then`, `no-empty`, and no `../` imports.
- The code samples in `docs/patterns/commands.md` and `testing.md` are reformatted to Prettier's defaults, agreed with you.
- Also adds `.github/workflows/report-task-status.yml`, as LUME-6 did in lume-tokens, so this task's status follows this pull request; LUME-37 adds the rest of CI.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `#/` imports are mapped as `"#/*.js"` in `package.json`'s `imports`: `types` and `development` point at `src/*.ts`, `default` at `dist/*.js`. TypeScript, Vitest and the built tool all resolve them as they are; no alias tool.
- `apiConfig` is a getter that reads the environment again, not a field set in `init`, so it needs no `!`. `init` reads it first, so a missing key still fails before anything runs.
- A `Failure`'s sentence is its `message`. It lives in `src/output/failure.ts`, now in `docs/patterns/commands.md`'s code tree.
- Under `--json`, the missing-key failure is one line of JSON on stderr, written with `ux.stderr`: oclif's own `logToStderr` stays silent under `--json`.
- oclif prints through `console`, which Vitest intercepts by default, so `vitest.config.ts` sets `disableConsoleIntercept` for `captureOutput` to see it.
- Imports are one block with no blank lines, as `conventions.md` says: `simple-import-sort` takes one group, since its default groups add blank lines.
- TypeScript is pinned to 6.0, the newest typescript-eslint supports; `eslint-plugin-import-x` is registered as `import`, so the rule reads `import/no-default-export` as the conventions name it.
- From review: lint rules aren't tested, since they're the linter's; AC #3 is a check, below. `patterns/testing.md` says so.
- Markdown stays out of Prettier, as in lume-tokens; the code samples in the docs were run through it by hand.
- `pnpm check` runs the format check, lint, the type check and the tests; commitlint and its hook come with LUME-37.
- From the fresh review:
  - A key or address of only spaces counts as unset.
  - `lume/extends-lume-command` follows `export default Name;` to its class, and checks that `LumeCommand` is imported from `#/lume-command.js`, so a local class of that name doesn't pass.
  - `process.exitCode` is refused in commands too, since `patterns/commands.md` says a command never sets an exit code; `conventions.md` "Rules lint enforces" says so.
  - `conventions.md` names `no-restricted-syntax` for `enum`; `patterns/commands.md` says commands get `this.apiConfig` until `lume invite` brings the client.
  - Left for LUME-50, which brings `output/errors.ts`: under `--json`, an error that isn't a `Failure` (a bad flag, say) is printed by oclif as its own JSON on stdout, not as `{"code", "title"}` on stderr with exit 2.
  - Left as they are: an empty description or example, `globalThis.console` and `process.stdout.write` pass lint; each is a deliberate dodge that review catches.
- From review: tests sit in `describe` blocks and use `it`, enforced by `@vitest/eslint-plugin`'s `require-top-level-describe` and `consistent-test-it`; `conventions.md`'s Code style table and `patterns/testing.md` say so.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-cli/pull/1
<!-- SECTION:FINAL_SUMMARY:END -->
