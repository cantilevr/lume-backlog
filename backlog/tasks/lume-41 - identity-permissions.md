---
id: LUME-41
title: 'identity: permissions'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T15:15:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-40
type: feature
project: lume-api
ordinal: 41000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/identity/application.md, modules/platform/security/actors.md, patterns/permissions.md
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 IdentityApiImpl replaces DenyingPermissionGate: `allows` grants what the actor's own list holds, and for a person what their role in the account grants, read on every check
- [x] #2 `granted` lists every permission the role grants there, spelled out; admin, system and person permissions are never in it
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Slice 1, Invite an owner: `identity` becomes the `PermissionGate`. Built from `docs/modules/identity/application.md` and `domain.md`, `docs/modules/platform/security/actors.md` and `docs/patterns/permissions.md`.

- **The catalogue** (agreed before building): `platform.security.DeclaredPermissions`, an interface with `roles`, `anonymous`, `person`, `admin` and `system`, each a `Set<Permission>`. Each module's `<Module>Permissions` object implements it and is registered as a bean. `PermissionCatalogue`, a `platform.security` component, collects every bean and answers `roles`, the union of every module's role permissions, and `own(actor)`, the union for that actor's kind. At startup it refuses a role permission that is also an admin, system or person permission, since no role ever holds those.
- **`Actor.own` goes**: the catalogue answers it instead, since `platform` can't hold the modules' lists.
- **Domain**: `Role.grants(permission)`. `OWNER` grants every permission.
- **Reading the role**: `MembershipRepository.find` already exists. `PersonReader.roleIn(person, account)` is `@OutsideAccount` and read-only, and answers the membership's role, or none.
- **`IdentityApiImpl` implements `PermissionGate`**:
  - `allows` is true when the permission is in `catalogue.own(actor)`. For a `PersonActor` with an account, it is also true when the permission is a role permission and the role read there, on every check, grants it.
  - `granted` is the catalogue's role permissions that the actor's role in the account grants. It is empty for an actor who isn't a person, or a person with no membership there.
- **Defaults**: `DenyingPermissionGate` and its bean are removed, since `identity` now always provides the gate. `NoProductGate` stays until `account`. `DefaultGatesTest` keeps only the product half. `TestGates` becomes `@Primary`, so the tests that import it still use it over the real gate.
- **Tests** (Spring and Postgres, in `IdentityApiTest` or a new `PermissionGateTest`, with a test `DeclaredPermissions` bean built from `TestPermissions`):
  - `allows`: each actor gets their own permissions; an owner gets a role permission in their account, but not in another account, and not with no account; a person with no membership gets nothing but their own; an owner never gets an admin or system permission; the role is read on every check (a membership added after a refusal, or removed after an allowed check, is seen on the next check); a person also gets the anonymous permissions.
  - `granted`: an owner gets every role permission and none of the others; other actors, and a non-member, get nothing.
  - The dispatcher's gate is `IdentityApiImpl`: an owner's `TestCommand` runs.
  - The catalogue refuses a permission declared both for roles and for admin.
  - `Role.grants` gets a domain test.
- **Docs**: `actors.md` (no `own`; the catalogue; no `DenyingPermissionGate`), `patterns/permissions.md` (how a module declares its permissions), and identity's `application.md` and `domain.md` where the code settles them.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- Agreed before building: the catalogue, filled by each module's `DeclaredPermissions` bean, replaces `Actor.own`.
- Venue roles aren't built: there are no venues yet, and `allows` takes no venue.
- `DeclaredPermissions` defaults each set to empty, so a module overrides only the sets it has. `PermissionCatalogue` takes a `List<DeclaredPermissions>`: with no module declaring any yet, Spring injects an empty list and the gate allows nothing.
- No `IdentityPermissions` yet: none of identity's use cases exist, and each brings its own permission.
- A permission no module declares is never granted, even to an owner. `OWNER` grants every permission in the domain, and the gate first checks that the permission is in `catalogue.roles`.
- **A person holds the open permissions** (agreed with the user): `PermissionCatalogue.own(PersonActor)` is the person permissions and the anonymous ones, so a signed-in person can do everything an anonymous caller can. `authentication.md`, `permissions.md`, `actors.md` and identity's `application.md` say so.
- **How a module's `<Module>Permissions` object becomes a bean** is left for the first task that declares one (agreed with the user): a Kotlin `object` can't be component-scanned, so it will likely be a `@Bean` method.
- `TestGates` is `@Primary`, since `identity`'s gate is now always a bean: the tests that import it still use it.
- **A fresh-context review** found no bugs in the code (transactions, row-level security, the empty list and the two gates checked). Fixed from it:
  - "read on every check" is tested both ways: a membership added after a refusal, and one removed after an allowed check (`PersonBuilder.removeMembership`).
  - `granted`'s test compares with `PermissionCatalogue.roles`, so it holds once real modules declare role permissions.
  - `permissions.md` no longer claims a permission sits in one set only; it states the check the catalogue makes.
  - Stale lines: `jobs.md` (`SecurityDefaults` declares only `NoProductGate`), `actors.md` (actors carry no permissions; the diagram's arrow is from `IdentityApiImpl`), `platform/testing/testing.md` (identity's fixtures, a broken wrap).
  - Test style: the dispatcher tests are in a `@Nested` group; the catalogue tests key actors by map and holders by enum; `makeOwner` returns the membership; a clearer startup error.
- `PersonBuilder.makeOwner(account, person)` is new, so a test can add a membership after a refused check and see the next check read it. `DeclaredTestPermissions` declares the test module's permissions, imported only by the gate's tests.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/22
<!-- SECTION:FINAL_SUMMARY:END -->
