---
name: doc-updates
description: How lume's documents are updated after a milestone lands. Read when applying a landed milestone's "Docs to update", whether from the land milestone workflow or by hand.
---

# Updating the documents after a landing

## 1. Collect

- The milestone's merged pull requests, in every repo it touched:
  `gh pr list --base <integration branch> --state merged`. In `lume-backlog`, whose task pull requests
  merge into `main`, the merged pull requests whose title names one of the milestone's tasks.
- The "Docs to update" section of each.

## 2. Apply

- Apply each item following the docs skill: the right document, the Glossary's terms, ASCII, and
  whatever else the change makes stale.
- Mark the deliverable Delivered, with today's date, in its release document.
- Delete from `lume-designs` the designs of the pages the milestone built, and from each app's page
  docs the links to them: one pull request in `lume-designs`, and one in each app.

## 3. Check the skills

Read every skill in `lume-backlog/plugin/skills/` against the documents it points to, and list anything
that no longer matches.

## 4. Hand it to the user

- In CI, the pull request is the draft: open it in `lume-backlog` with every change. Its description
  lists what was applied from which pull request, the skills that no longer match, and any item you
  could not settle, as a question. Never guess.
- Locally, show the same in chat and commit after the user signs off.
