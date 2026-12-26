# lume

The planning and documentation home for lume: the vision, the roadmap, business documents, decisions
that cross deployables, and every task. Code lives in its own repos.

## What lives here

- Anything about the business.
- Anything that concerns more than one deployable.
- Every task, for every repo, labelled with the repo it belongs to.

What concerns only one deployable (its internals, its own decisions) lives in that deployable's repo.

## Where to start

| Read | For |
|---|---|
| doc-1 Vision | What lume is, who it is for, where it goes |
| doc-2 Product lines | The products lume is made of and what each needs |
| doc-3 Roadmap | The stages and releases lume ships in, in order, and their lead times |
| doc-33 Foundation release | The Foundation release's deliverables and their status |
| doc-12 Cellar release | The Cellar release's deliverables and their status |
| doc-15 Menu release | The Menu release's deliverables and their status |
| doc-34 Team release | The Team release's deliverables and their status |
| doc-35 Floor release | The Floor release's deliverables and their status |
| doc-36 Reservations release | The Reservations release's deliverables and their status |
| doc-37 CRM release | The CRM release's deliverables and their status |
| doc-38 POS release | The POS release's deliverables and their status |
| doc-39 Delivery release | The Delivery release's deliverables and their status |
| doc-40 Stock release | The Stock release's deliverables and their status |
| doc-41 Analytics release | The Analytics release's deliverables and their status |
| doc-42 Restaurant apps release | The Restaurant apps release's deliverables and their status |
| doc-4 Cellar | The first product: what it is and does |
| doc-13 Menu | A restaurant's menu, kept in Console and read by guests |
| doc-16 Team | Who works at the restaurant, in which role, and when |
| doc-18 Floor | The restaurant's room, its tables and what happens at each |
| doc-21 Reservations | Bookings from every channel, placed on the floor automatically |
| doc-22 CRM | What a restaurant knows about its guests, and how it stays in touch |
| doc-23 Orders | Orders from staff and guests, sent straight to the kitchen |
| doc-24 Kitchen | What the kitchen makes next, split by station |
| doc-26 Payments | How guests pay, at the table or the counter |
| doc-27 Invoicing | The legal invoice for every payment, and the accountant's records |
| doc-28 Delivery | Orders delivered through the platforms or the restaurant's own couriers |
| doc-29 Stock | What the restaurant holds, drawn down by sales, topped up from suppliers |
| doc-30 Analytics | What the restaurant learns from everything lume sees |
| doc-31 Restaurant apps | Each restaurant's own branded app for its guests |
| doc-8 Console | The app customers manage their products from |
| doc-10 lume-cli | The internal tool that invites customers and turns products on |
| doc-46 Agents | The MCP server through which customers' own agents work in lume |
| doc-14 lume-guest | The web app restaurant guests use |
| doc-17 lume-staff | The app each staff member uses on their phone |
| doc-19 lume-floor | The shared tablet at the entrance where the room is run |
| doc-25 lume-kitchen | The screen at a kitchen station |
| doc-32 lume-pos | The shared tablet at the counter for orders and payments |
| doc-9 Glossary | The words lume uses, and what each means |
| doc-5 System overview | The deployables, repos and infrastructure, and why |
| doc-45 Use case views | Which of the API's use cases each capability is built from |
| doc-43 Target architecture | The structure lume builds toward: its context, containers, tenancy and identity, and the use cases across products |
| doc-6 Development lifecycle | How work goes from a task to production |
| doc-7 Engineering conventions | The rules every repo follows |
| doc-11 Workspace | How the repos sit on disk and how agents work in them |
| doc-47 Brand | Canja, lume's new name: how it speaks and looks, what its products are called, where it appears |
| doc-20 Legal and compliance | Personal data lume holds, and what must exist before selling |
| doc-44 Approvals | The outside approvals lume needs, how each is started, and where each stands |

Everything is read with [Backlog.md](https://backlog.md): `backlog doc list`, `backlog decision list`,
`backlog task list --plain`, or `backlog browser` for the board. Plain lists stop at 50 items;
`--max-count <n>` shows more.

## How work is planned

1. Vision: rarely changes, commits to nothing.
2. Roadmap: the stages lume is built in, each a set of releases after which lume can sell something
   new, and the lead times to start early; kept broad.
3. Products and apps: every product has a living document under `products/` from the start, holding the
   full picture: what it is, who uses it, where it is used (its module in Console, its app) and its
   capabilities, in order of priority, and, once delivered, how each behaves: the flows the people
   using it go through. An app that serves several products, such as Console, has its
   own document under `apps/`, with its capabilities ordered the same way. They describe what a product
   does, never when.
4. Releases: each release in the Roadmap has a release document under `roadmap/` listing its
   deliverables in order. A deliverable is a named group of capabilities across the products and apps
   it touches, named by their numbers in those documents, with a status: Planned, In progress, or
   Delivered with its date. Low-value capabilities are listed under Later, as deliverables whose order
   follows what customers ask for.
5. Milestones and tasks: each deliverable is one milestone, named after its release and deliverable
   ("Cellar: Catalogue"), something you can show. The milestone and its tasks hold the detail (exact
   scope, acceptance criteria) and are written when the deliverable is next. One milestone is
   implemented at a time.

### How capabilities are ordered

Each capability has a value, an effort and what it needs first.

| Level | Value | Effort |
|---|---|---|
| High | Needed to use the product on its own, or to switch to it | About four days |
| Medium | Makes the product worth paying for | About two days |
| Low | Makes the product better | About a day |

The order follows from them:

1. A capability never comes before what it needs.
2. Then by value minus effort, counting High as 3, Medium as 2 and Low as 1 on both.
3. A capability others need takes the best score among them.
4. On a tie, the higher value first.
5. Anything still tied is the user's call, and the user can override any position.

Effort is scored as if the capability were built on its own; work it shares with another is noted
where it matters.

A task has a type (`feature`, `bug`, `chore`, `docs`, `spike`), a label naming the one repo it changes
(`lume-api`), one to five acceptance criteria, and labels naming the product or app it is for
(`cellar`, `console`, `cli`), left out when the repo's label already says it: all of Console's work is
what is labelled `console` or `lume-console`. A feature belongs to a milestone; other types may not,
and then, in a code repo, name an integration branch of their own. Anything not yet decided is a draft.
`scripts/check-tasks.sh` checks these rules on every commit and in CI.

What changed, task by task, is in Backlog's milestones and tasks and in the `LUME-<n>` commits between
two release tags; there is no changelog file.

## Setup

After cloning, run `git config core.hooksPath .githooks` once, so the task check runs before every
commit and commitlint checks every commit message. The task check needs `jq` and `backlog`, in the
version the workflows install (`npm install --global backlog.md@<version>`), updated by hand when they
move to a new one; the `commit-msg` hook runs commitlint through `npx`, so it needs Node.

## Code repos

Created so far, each on GitHub under `cantilevr`: `lume-api`, `lume-brand`, `lume-cellar`, `lume-cli`,
`lume-console`, `lume-designs`, `lume-infra`, `lume-site`, `lume-tokens`.

| Repo | Holds |
|---|---|
| `lume-api` | The API (Kotlin + Spring Boot) |
| `lume-console` | Console (Vite + React) |
| `lume-cellar` | Cellar's public catalogue (Next.js) |
| `lume-site` | lume's own site at lumeserve.com: what lume is, the contact, the legal texts (Astro, static) |
| `lume-tokens` | The design tokens every app, email and native app takes its look from |
| `lume-infra` | Terraform, Helm charts, Argo CD |
| `lume-cli` | The internal command-line tool (TypeScript) |
| `lume-brand` | Canja's logo, icon, brand rules and design canvas |
| `lume-designs` | Throwaway designs of the apps' pages (Vite, shadcn/ui), published only for review, never deployed |
