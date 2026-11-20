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
| doc-3 Roadmap | The order the products ship in |
| doc-4 Cellar | The first product: what it is and its deliverables |
| doc-8 Backoffice | The app customers manage their products from |
| doc-10 lume-cli | The internal tool that invites customers and turns products on |
| doc-9 Glossary | The words lume uses, and what each means |
| doc-5 System overview | The deployables, repos and infrastructure, and why |
| doc-6 Development lifecycle | How work goes from a task to production |
| doc-7 Engineering conventions | The rules every repo follows |
| doc-11 Workspace | How the repos sit on disk and how agents work in them |

Everything is read with [Backlog.md](https://backlog.md): `backlog doc list`, `backlog decision list`,
`backlog task list --plain`, or `backlog browser` for the board.

## How work is planned

1. Vision: rarely changes, commits to nothing.
2. Roadmap: the order the products ship in, kept broad.
3. Products: every product has a living document under `products/` from the start. It holds the full
   picture (capabilities, where the product is used: its module in Backoffice, its app), and its
   deliverables in order, each a named group of capabilities with a status: Planned, In progress, or
   Delivered with its date. An app that serves several products, such as Backoffice, has its own
   document under `apps/`.
4. Milestones and tasks: a deliverable's detail (exact scope, acceptance criteria, tasks) is written as a
   milestone when the deliverable is next. One milestone is implemented at a time. A milestone is named
   after its release and deliverable ("Cellar: Foundation"), 1-3 weeks long, something you can show. Its
   tasks carry the release label (`cellar`) and the repo label.

What changed, task by task, is in Backlog's milestones and tasks and in the `LUME-<n>` commits between
two release tags; there is no changelog file.

## Code repos

None created yet.

| Repo | Holds |
|---|---|
| `lume-api` | The API (Kotlin + Spring Boot) |
| `lume-backoffice` | The back office (Vite + React) |
| `lume-cellar` | Cellar's public catalogue (Next.js) |
| `lume-ui` | Shared React components |
| `lume-infra` | Terraform, Helm charts, Argo CD |
| `lume-cli` | The internal command-line tool (TypeScript) |
