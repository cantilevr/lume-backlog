---
id: doc-33
title: Foundation release
type: specification
created_date: '2026-11-23T23:18:00Z'
updated_date: '2026-12-07T13:19:00Z'
---
The deliverables of the Foundation release, in order. Each deliverable is one milestone, named after it
("Foundation: Sign-in"). The numbers are capabilities in the app docs named before them.

| # | Deliverable | Brings | Status |
|---|---|---|---|
| 1 | Sign-in | **Console:** 1 sign in and the home, 2 account details. **lume-cli:** 1 invite, 2 products on or off, 4 list accounts. **Infrastructure:** the repos, the cluster and the pipelines, deployed to production; task status following pull requests; the land milestone workflow; doc updates as each task merges; a pull request template in each repo. **lume-api:** its conventions, enforced by ktlint, detekt, Konsist and Spring Modulith; the patterns every module follows (tenancy, identity and permissions, history and undo, events between modules, money, time and language, offline sync), designed before the first module; one template module drawn in full; the conceptual ERD and each module's class and sequence diagrams in its docs | Delivered 2026-12-07 |

## Later

Low-value deliverables, in the order customers ask for them.

| Deliverable | Brings |
|---|---|
| Invite by SMS | **lume-cli:** 5 the invite link sent by SMS |
| Environment | **lume-cli:** 6 a flag chooses the environment, once staging exists |
