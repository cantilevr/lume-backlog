---
id: LUME-47
title: Generate the clients
status: In Review
assignee: []
created_date: '2026-11-27T01:13:00Z'
updated_date: '2026-12-02T22:43:00Z'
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
- [ ] #1 The build generates @cantilevr/lume-api-client and @cantilevr/lume-api-admin-client with Orval from their groups of the spec: the types, one function per operation id, and a Zod schema per request
- [ ] #2 Each exports `Permission` and `permissionOf` by operation id, written by the script from the security scopes, and its refusal codes, with a test reading them
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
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
- **Each package's `src/index.ts`** re-exports the generated code and the extras.
- **CI**: `check.yml` runs `pnpm --dir clients check`, which covers generate, typecheck, format check and test. Node setup follows the `emails` action's pattern.
- **Tests** (vitest): for each client, the exports are read back against its spec file. They check `permissionOf` for every operation, `Permission` against the enum, `refusalsOf` and `refusalCodes`, a generated function per operation id, and a Zod schema per request that enforces the value types' rules.
- **Docs**: `docs/modules/platform/web/openapi.md`, "The clients", gets the layout, react-query for the public client, and `refusalsOf` / `refusalCodes`.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Orval already generates `Permission` from the spec's enum, so the script doesn't write it.
- With no paths, Orval's `zod` mode writes every component schema (`Email`, `Language`, `Problem`…). These clash with the types' names when `index.ts` re-exports both. `openapi.json` has no operations until LUME-51, so `orval.config.ts` skips the zod target for a spec with no operations and the script writes an empty `api.zod.ts`.
- Generated code isn't formatted. `.prettierignore` skips `src/generated/`, and the workspace takes `emails`' `.prettierrc` (`printWidth: 100`).
- For now each package's `exports` points at `src/index.ts`. Building it to JavaScript for publishing is LUME-49's job, and the mutator (`httpClient` is plain `fetch` until then) is LUME-48's.
- `clients/` is added to `.dockerignore`. The image doesn't need it.
- The tests use `describe.each` over both clients. Most checks are vacuous for the public client until it has operations, except `Permission`.
<!-- SECTION:NOTES:END -->
