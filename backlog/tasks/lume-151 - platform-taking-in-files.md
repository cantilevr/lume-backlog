---
id: LUME-151
title: 'platform: taking in files'
status: In Progress
assignee: []
created_date: '2026-12-08T15:26:12Z'
updated_date: '2026-12-11T15:56:00Z'
labels:
  - cellar
milestone: m-1
dependencies:
  - LUME-149
type: feature
project: lume-api
ordinal: 126000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 4 of Cellar: Catalogue, Photos.

Built from `modules/platform/files/files.md` (`FileIntake`, public only; visibility comes with Import). Builds `FileIntake` (`prepareUpload`, `accept`, `unused`, `delete`, `publicUrl`), and `FileRules.notUploaded`.

Docs to update: none.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 `prepareUpload` refuses a declared type or size the rules don't allow, and signs a pending key for 10 minutes.
- [ ] #2 `accept` refuses a key outside the account's pending prefix, a missing file, or one replaced while it was checked. It copies the file under the module's prefix as its real type.
- [ ] #3 `unused` answers the files under a prefix that aren't current and were written a day or more ago.
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
From `docs/modules/platform/files/files.md` (`FileIntake`) and `docs/patterns/files.md`, public files only: visibility, `acceptAll`, `read` and the private bucket come with Import.

- `FileRules` gains `notUploaded`, the code a module refuses a key with that holds no file it can take. `LogoFiles` passes `account.logo.not_uploaded`; it otherwise stays as it is (moving the logo onto `FileIntake` is a task of its own).
- `FileIntake`, a `@Service` in `platform.files`, over `FileStore` and the clock, doing what `LogoFiles` does for any module and rules, throwing `InvalidValue` with the rules' codes so the use case wraps it on its own field:
  - `prepareUpload(account, rules, contentType, size)`: `rules.checkDeclared`, then signs a fresh pending key for 10 minutes as the declared type;
  - `accept(account, module, pendingKey, rules)`: `notUploaded` for a key that isn't exactly the account's pending prefix and a UUID, nothing at the key, or a copy refused because the file was replaced; `rules.check` the stored file; copies it to `FileKeys.final(account, module, type)` as its real type;
  - `unused(account, module, current)`: the keys under the module's prefix not in `current` and written a day or more ago;
  - `delete(keys)` and `publicUrl(key)`.
- `FileIntakeTest`, plain objects over `FakeFileStore` and `TestClock`, one test per refusal and per rule in the criteria.
- `files.md` updated where it says what this release's `FileIntake` takes, if it differs from the code.
<!-- SECTION:PLAN:END -->
