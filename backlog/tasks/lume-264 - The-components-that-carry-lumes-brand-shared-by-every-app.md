---
id: LUME-264
title: The components that carry lume's brand, shared by every app
status: To Do
assignee: []
created_date: '2026-12-15T14:39:23Z'
updated_date: '2026-12-17T16:29:51Z'
labels:
  - console
  - cellar
dependencies: []
type: spike
project: lume-backlog
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The components through which lume's theme and branding show must be the exact same in every app, and more apps are coming: lume-guest on the web, the staff apps on shared tablets and screens, and the restaurant apps in React Native for iPhone and Android (doc-5). Today Console's `ui/` and lume-cellar's `ui/` each hold their own copy of shadcn's components and their own on them, drawn from lume-tokens; the copies have already drifted (`button`, `empty`, `spinner`). doc-5 says each app owns its components, while Console's `features.md` says a component a second app needs moves to a package shared by both.

It settles:
- Which components carry the brand, and so are shared, and which stay an app's own (Console's `AppShell`, lume-cellar's `SiteHeader`).
- Whether one package serves both the web apps and React Native (react-native-web, one API with a web and a native implementation, or another way), and how native components take lume-tokens' values, which reach them as TypeScript values rather than CSS variables.
- How a brand component works rendered on the server without JavaScript in lume-cellar (whose select is the native one, where Console's is Radix's) and in Console's client-only Vite app (`rsc: false`).
- A new repo (`lume-ui`?) or a second package in lume-tokens; how it is built, versioned and released, as lume-tokens is; how each web app's Tailwind finds the package's classes; and how shadcn's updates by hand (Console's conventions) work from a package.

lume-site, in Astro and plain CSS, takes the brand from lume-tokens alone.

Not part of Cellar: Shared catalogue: its result plans the tasks in each repo.

Built from doc-5 (the deployables, Shared packages), doc-14, doc-31; lume-console `docs/conventions.md` (shadcn's components) and `docs/patterns/features.md`; lume-cellar `docs/patterns/layout.md`; lume-tokens `docs/README.md`.

Docs to update: a decision record, and doc-5 (the new package, in place of "each app owns its components"), in this task's own pull request.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 A decision record lists the components that carry the brand and are shared, and those that stay each app's own
- [ ] #2 It says where the shared components live, how they are built, versioned and released, and how each web app and each React Native app takes them
- [ ] #3 It says how one brand component works rendered on the server without JavaScript, in a client-only web app, and in React Native
- [ ] #4 A prototype shows one brand component rendered by lume-cellar on the server, by Console in the browser, and by a React Native app on iPhone and Android
- [ ] #5 Its Docs to update names doc-5's change, and the changes to Console's features.md and lume-cellar's layout.md that the move brings
<!-- AC:END -->

## Definition of Done
<!-- DOD:BEGIN -->
- [ ] #1 Acceptance criteria verified
- [ ] #2 CI green
- [ ] #3 Docs to update noted, or none needed
<!-- DOD:END -->
