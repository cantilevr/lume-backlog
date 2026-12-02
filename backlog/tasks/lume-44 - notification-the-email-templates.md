---
id: LUME-44
title: 'notification: the email templates'
status: Done
assignee: []
created_date: '2026-11-27T01:12:00Z'
updated_date: '2026-12-02T19:14:00Z'
labels: []
milestone: m-0
dependencies:
  - LUME-43
type: feature
project: lume-api
ordinal: 44000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Slice 1: Invite an owner.

Built from: lume-api docs/modules/notification/emails.md; designs #email-sign-in, #email-invite

The designs: https://claude.ai/artifact/ACp8zsHfLyQ9AFe7f12HUs, each state at #<state>.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 React Email templates for the sign-in and the invite email, in Portuguese and English, match their designs in lume-designs and use @cantilevr/lume-tokens' values
- [x] #2 CI builds them in a Node step before `./gradlew check` and before the image, into the templates the API sends, as notification/emails.md says, and the Dockerfile copies them in; notification exists, so a test now fails when a module has no entry in Module or a base module's entry has no module
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [x] #1 Acceptance criteria verified
- [x] #2 CI green
- [x] #3 Docs to update noted, or none needed
<!-- DOD:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
The emails are written in React Email in `emails/`, built into templates in `notification`'s resources, and filled by `MustacheEmailTemplates`; `notification` exists from this task on.

- **`emails/`**: its own pnpm package (React Email's `react-email` and `@react-email/render`, React, `@cantilevr/lume-tokens`), checked with `prettier` and `tsc`. One shared `Layout`, taken from lume-designs' `Email.tsx`, and `SignIn` and `Invite`, each holding its copy from `emails.md` in Portuguese and English, with the placeholders `{{name}}`, `{{accountName}}` and `{{link}}`.
- **The build**: `build.tsx` calls React Email's `render()` for every kind and language, and writes `<kind>.<lang>.html`, `.txt` (React Email's plain text) and `.subject` into `src/main/resources/com/lumeserve/api/notification/internal/adapter/templates/`, which git ignores. React Email's `export` can't render one component per language or write a subject (agreed in chat).
- **CI**: a composite action, `.github/actions/emails`, sets up Node and pnpm with `PACKAGES_READ_TOKEN` and builds the emails; `check` runs it before `./gradlew check`, and `image` and `release` before building the image. The Dockerfile's Gradle stage copies them in with `src/main`, so the image needs neither Node nor the token.
- **notification**: `EmailKind` (`SIGN_IN`, `INVITE`), the `EmailTemplates` port with `render(kind, language, values)` answering `Rendered` (subject, html, text), and `MustacheEmailTemplates` with JMustache: the HTML is filled with HTML escaping, the text and subject without it (agreed in chat).
- **Tests**: every email renders in both languages with its values and no placeholder left; a missing value fails; a value in the text and subject isn't HTML-escaped. `ModulesTest` fails when a module has no entry in `Module`, or a base module's entry has no module.
- Not guarded: an image built without the emails step has no templates; only CI builds the image, always after it (agreed to skip).
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
- `@react-email/components`, which lume-designs uses, is deprecated; its components now come from React Email 6's `react-email` package, with `@react-email/render` for `render`. The layout is otherwise lume-designs' `Email.tsx`.
- Its components are run by `tsx`; `esbuild`'s install script is left off in `pnpm-workspace.yaml`, as its binary comes from its platform package.
- JMustache escapes `=` in the HTML, so the link's `#token=` is written `#token&#x3D;` in the `href`: valid HTML, which every client decodes to the same link. The test checks that form.
- `MustacheEmailTemplates` compiles every template when it starts, so a missing file stops the API, naming the file and `pnpm --dir emails build`.
- The Dockerfile's `COPY src/main src/main` already copies the built templates; `.dockerignore` now leaves out `emails/`, so its `node_modules` stay out of the build context. Checked by building the image locally: its jar holds all 12 files.
- `ModulesTest` matches a module's package to its `Module` key without the hyphen (`restaurant-apps` is `restaurantapps`).
- React Email 6's `Body` writes `lang="en"` on the body by default, so `Layout` passes the email's language to it as well as to `Html`; the test checks every `lang` in the HTML.
- The plain text keeps the heading as written: html-to-text puts an `h1` in capitals by default.
- `./gradlew check` now needs the emails built first, since `MustacheEmailTemplates` loads them when the API starts; `testing.md`, `conventions.md` and `emails.md` say so.
- The emails keep `lume-tokens`' `font.sans`, as the design does, though `emails.md` said "the system font" (agreed in the PR conversation); email clients don't load Geist, so they fall back to it.
- Detekt's "19 compiler errors found during analysis" was there before this task (it shows in LUME-43's CI too).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
https://github.com/cantilevr/lume-api/pull/25
<!-- SECTION:FINAL_SUMMARY:END -->
