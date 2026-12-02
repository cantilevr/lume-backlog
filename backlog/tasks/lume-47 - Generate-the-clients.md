---
id: LUME-47
title: Generate the clients
status: Done
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-02T23:27:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-46
type: chore
project: lume-api
ordinal: 47000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/platform/web/openapi.md "The clients"
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The build generates @cantilevr/lume-api-client and @cantilevr/lume-api-admin-client with Orval from their groups of the spec: the types, one function per operation id, and a Zod schema per request
- [x] #2 Each exports `Permission` and `permissionOf` by operation id, written by the script from the security scopes, and its refusal codes, with a test reading them
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
`@cantilevr/lume-api-client` and `@cantilevr/lume-api-admin-client` are generated with Orval from `openapi.json` and `openapi-admin.json`. Each gets `Permission`, `permissionOf` and its refusal codes, written by a script, since Orval doesn't read security scopes. Three choices were agreed in chat: the layout, react-query for the public client, and the refusal exports.

- **Layout**: one pnpm workspace, `clients/`, beside `emails/`. `orval.config.ts` and `scripts/extras.ts` sit at its root, with packages `api-client/` and `admin-client/`. Generated code goes in each package's `src/generated/` and is gitignored. LUME-48's mutator joins this workspace.
- **Orval**: the public client uses `client: 'react-query'`, so it has the plain functions plus the hooks, query options and keys that the console's `patterns/data.md` uses. `@tanstack/react-query` is a peer dependency. The admin client uses `client: 'fetch'`. Both get a second target with `client: 'zod'`: one Zod schema per request, carrying the spec's rules (`minLength`, `maxLength`, `format`, `enum`). Functions are named after operation ids (`inviteOwner`).
- **The script** (`scripts/extras.ts`, run after Orval) reads each spec and writes `src/generated/extras.ts`. `Permission` comes from Orval, as a type and a const, out of the spec's enum.
  - `permissionOf`, each operation's security scope by operation id.
  - `refusalsOf`, each operation's codes from its `default` problem response.
  - `refusalCodes` (every code in the spec) and the `RefusalCode` type.
- **Each package's `src/index.ts`** re-exports the generated code and the extras, with the Zod schemas under one namespace, `schemas` (agreed in chat after review).
- **CI**: `check.yml` runs `pnpm --dir clients check`, which covers generate, typecheck, format check and test. Node setup follows the `emails` action's pattern.
- **Tests** (vitest): for each client, the exports are read back against its spec file. They check `permissionOf` for every operation, `Permission` against the enum, `refusalsOf` and `refusalCodes`, a generated function per operation id, and a Zod schema per request that enforces the value types' rules.
- **Docs**: `docs/modules/platform/web/openapi.md`, "The clients", gets the layout, react-query for the public client, and `refusalsOf` / `refusalCodes`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Orval already generates `Permission` from the spec's enum, so the script doesn't write it.
- Review fixes (a fresh-context review, agreed in chat):
  - Orval's two modes name things differently. `<Op>Params` is the query's type in the client's output, but the path's schema in the zod output, so re-exporting both flat breaks `tsc` at the first operation with both path and query params. This was reproduced with a temporary spec. The Zod schemas are now exported as `schemas` (`schemas.InviteOwnerBody`). That also removes the first version's workaround for an empty spec, where Orval's zod mode writes every component schema under the types' names.
  - The console's docs use names Orval doesn't generate. The console's docs follow Orval (agreed in chat), so it's listed under Docs to update.
  - The `.gitignore` fix hadn't been staged in the second commit. It is now in the third.
  - `testing.md`'s "Running" no longer says `./gradlew check` runs everything. The unused `jsx` option and the `react` peer dependency are gone (`@tanstack/react-query` brings `react` as its own peer).
- Generated code isn't formatted. `.prettierignore` skips `src/generated/`, and the workspace takes `emails`' `.prettierrc` (`printWidth: 100`).
- For now each package's `exports` points at `src/index.ts`. Building it to JavaScript for publishing is LUME-49's job, and the mutator (`httpClient` is plain `fetch` until then) is LUME-48's.
- `clients/.gitignore` needs `**/src/generated/`: a pattern with a slash in the middle is anchored to the `.gitignore`'s own directory, so the first commit included the generated files by mistake. The second commit removes them.
- `clients/` is added to `.dockerignore`. The image doesn't need it.
- The tests use `describe.each` over both clients. Most checks are vacuous for the public client until it has operations, except `Permission`.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/28
<!-- SECTION:FINAL_SUMMARY:END -->
