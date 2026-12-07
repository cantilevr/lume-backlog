---
name: docs
description: How lume's documents are organised and written, and how a change to one is agreed. Read before writing, changing or reviewing anything in lume-backlog - a product, app, release, roadmap, vision, architecture or engineering document, a decision, the Glossary, the README or CLAUDE.md. Also read when a document looks stale or contradicts another.
---

# Writing lume's documents

lume's documents live in `lume-backlog/backlog/docs/`. They are read and written only through the
`backlog` CLI.

## 1. Find where it belongs

| Folder | Holds | Never holds |
|---|---|---|
| `vision/` | Vision, Product lines, Glossary | Plans with dates |
| `roadmap/` | The Roadmap (stages and releases in order, and lead times) and one release document per release (its deliverables, in order, each with a status, and its Low-value ones under Later) | What a product does |
| `products/` | One per product: what it is, who uses it (a use case diagram, one use case per capability, numbered alike), where it is used, its capabilities in order of priority | When anything ships |
| `apps/` | One per app that serves several products (Console, lume-cli): what belongs to the app rather than to any product | A single product's behaviour |
| `architecture/` | The System overview, a snapshot of the deployed system; the Target architecture, the structure every deliverable builds toward (C4 context and containers, tenancy and identity, use cases across products) | Justifications, options considered, schedules, how it got there; what concerns one repo, such as the API's modules, classes and entities |
| `engineering/` | Development lifecycle, Engineering conventions, Workspace | A single repo's conventions |
| `business/` | Pricing, market, brand, legal, once they exist | Engineering |

Whatever concerns one repo only (how it is built, its folder layout, its own conventions) goes in that
repo's docs, not here.

## 2. Read before writing

- The Glossary, and use its terms (product, app, module...). A new term, or a term used two ways, goes
  into the Glossary in the same change.
- Every document that mentions the same thing. Search for it, so a change in one is not contradicted by
  another.

## 3. Agree it with the user

- The user decides; you suggest. Ask your questions first, then show the draft in chat. Create or
  change the document only after they sign it off.
- Recommend one option rather than listing every option, and start from the problem, in plain words.
- A fork the user has not settled goes under "Open" as a question. It is never written as decided.

## 4. Write it

- In ASCII: no typographic quotes, dashes, ellipses or arrows. Product copy, words of other languages,
  emoji and currency symbols keep their own characters.
- Tables for anything with structure; mermaid for diagrams.
- Describe the present. Reasons and history live in git, not in the document.
- A product's or app's capabilities are one table, in order of priority: number, capability, value,
  effort (High, Medium or Low, written in full) and what it needs, by number, or as "Menu 6" for
  another document's. How the order is set is in the README, under "How work is planned"; agree each
  value, effort and position with the user. A capability lives in one document only; any other that
  mentions it points to it by number.

## 5. Save it

- `backlog doc create "<Title>" -p <folder> -t <type>`, then `backlog doc update <id> --content "..."`.
  Never edit the markdown files directly.
- A new document gets a row in the README's "Where to start" table.
- Fix whatever the change made stale in other documents, the README, CLAUDE.md and the skills under
  `lume-backlog/plugin/skills/`, in the same commit.
- Commit as `LUME-0: <what it does>`: a subject line only, no description, no trailers. A task's
  changes use its own id instead: in its pull request, or applied from its "Docs to update" (the
  doc-updates skill). A fix to the
  latest commit is amended into it.
