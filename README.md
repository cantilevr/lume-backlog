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

Everything is read with [Backlog.md](https://backlog.md): `backlog doc list`, `backlog decision list`,
`backlog task list --plain`, or `backlog browser` for the board.

## How work is planned

1. Vision: rarely changes, commits to nothing.
2. Roadmap: the order the products ship in, kept broad.
3. Products: a living document per product under `products/`, holding its deliverables, written when
   work on it starts.
4. Milestones and tasks: only for the current release. A milestone is named "R1: ...", 1-3 weeks long,
   something you can show. Its tasks carry the release label (`r1`) and the repo label.

## Code repos

| Repo | Deployable |
|---|---|
