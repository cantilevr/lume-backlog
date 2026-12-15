---
name: doc-updates
description: How a merged task's "Docs to update" is applied to lume's documents. Read when applying one, whether from the task status workflow or by hand.
---

# Applying a task's "Docs to update"

A code repo's task pull request lists, under "Docs to update", what it changed in `lume-backlog`'s
documents. When it merges into its integration branch, the task status workflow runs this skill
(doc-6, Doc updates).

## 1. Read

- The task (`backlog task view LUME-<n> --plain`), its pull request's description, and its "Docs to
  update" section.
- The docs skill (`plugin/skills/docs/SKILL.md`): it says where each thing belongs and how it is written.

## 2. Apply

- Apply each item that names a `lume-backlog` document, following the docs skill: the right document,
  the Glossary's terms, ASCII, and whatever else the change makes stale, the skills under
  `plugin/skills/` included. The items were agreed in the task's pull request, so apply them without
  asking first; the user's review of the doc pull request is the sign-off.
- In CI, save a document with `scripts/save-doc.sh doc-<n> <file>`, the file holding its whole new
  content.
- An item about the pull request's own repo's docs was done in that pull request: leave it.
- An item about another code repo's docs is not applied here: ask whether it becomes a draft.

## 3. Hand it to the user

- In CI, write the pull request's description; the workflow opens the pull request,
  `LUME-<n>: apply the docs of <repo>#<pr>`, with every change. It lists what was applied, in which
  document, and any item you could not settle, as a question. Never guess. The pull request is stacked
  on the doc pull requests still open (doc-6, Doc updates), so their changes are already in the files
  you edit.
- When no item needs a change, write the description all the same, saying why each one already holds:
  the workflow posts it as a comment on the task pull request instead of opening a pull request.
- Locally, show the same in chat and commit after the user signs off, with the same subject.
