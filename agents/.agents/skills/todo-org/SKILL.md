---
name: TODO.org Tasks
description: Add, update, and maintain task entries in the repository's TODO.org org-mode file. Use when the user asks to record, update, review, or complete a future task in TODO.org.
---

# Managing tasks in TODO.org

## Task file location

The task file lives in the Git common directory, so every branch and every worktree of a clone shares one file. Resolve it from the current directory:

```sh
TODO="$(git rev-parse --path-format=absolute --git-common-dir)/TODO.org"
```

Use the absolute form `--path-format=absolute`. A bare `--git-common-dir` prints a path relative to the current directory, which is wrong from subdirectories and linked worktrees. Run the command inside a Git repository. If it fails, stop and report it.

The file is untracked and protected from `git clean`. Never commit it and never copy it into the working tree.

Migration from the old layout: if a repository-root `TODO.org` exists and the common-dir `TODO.org` does not, move the root file to the common-dir path once, then continue. If both files exist, stop and ask the user which one to keep or how to merge them. Never overwrite an existing common-dir file.

- Append new entries; never rewrite or reorder unrelated entries.
- Leave the file's `#+TITLE` and `#+STARTUP` header intact.
- This is org-mode: use `*` headings, `:PROPERTIES:` drawers, and `- [ ]` checkboxes. Do not use Markdown syntax in the file.

## Entry format

Every task is a top-level heading:

```org
* TODO <area>: <short imperative title>  :tag1:tag2:
  :PROPERTIES:
  :CREATED:  [YYYY-MM-DD Day HH:MM]
  :ID:       <kebab-case-id>
  :END:

** Request
   What and why, including the current state of the code.

** Plan
   1. Concrete file-by-file step.
   2. Verification step.

** Risks
   - Breaking changes, behavioral drift, collisions.

** Done when
   - [ ] Verifiable check.
```

### Conventions

- `<area>` names the package or subject, e.g. `ast:`, `math:`, `cli:`.
- Tags are lowercase and short: `:ast:`, `:math:`, `:cli:`, `:parser:`, `:refactor:`, `:bug:`.
- `:CREATED:` uses the exact format `[2026-12-11 Fri 15:27]`.
- `:ID:` is unique, descriptive kebab-case (e.g. `math-fold-into-ast`).
- Tasks are repository-wide by default. Add an optional `:BRANCH: <name>` property to the `:PROPERTIES:` drawer when a task applies only to one branch. A task without `:BRANCH:` applies to every branch.
- Reference code with org markup and exact line numbers, and name the symbol next to them: `~cmd/dice/commands.go:35-45~ (evalCommand)`, not bare filenames. Line numbers let the implementing agent re-verify the reference after code moves.
- Request/current state must cite the symbols and paths needed to implement the task without re-discovery.
- Plan steps are numbered, concrete, and ordered; each names the file or command it touches.
- Done-when items must be observable: `make test` green, `go vet ./...` clean, a specific parse/CLI result, etc.

## Workflows

### Add a task

1. Resolve `$TODO` as described in "Task file location" and read it first to avoid duplicates and reuse a non-conflicting ID.
2. Write the request from the user's own words and verified code inspection on the current branch. Never invent scope the user did not ask for.
3. Add `:BRANCH: <name>` from `git branch --show-current` only if the task applies to one branch.
4. Append the entry at the end of the file, matching the existing section order: Request, Plan, Risks, Done when.
5. Re-read the new entry to confirm the heading, drawer, and checkboxes are well formed.

### Update a task

- Check the current branch with `git branch --show-current`. Before changing an entry, check that its `:BRANCH:` matches or is absent.
- Re-anchor line references against the current branch before updating them. If a recorded path or line belongs to another branch and does not match the current tree, correct it now and record the new location; leave branch-specific code unchanged.
- Flip checkboxes (`- [ ]` to `- [X]`) only when the condition is verified.
- Record new findings inside the existing section rather than creating a parallel entry for the same task.
- If file:line references went stale because code moved, update them.
- When every Done-when box is checked, change `TODO` to `DONE` and add a `:CLOSED: [YYYY-MM-DD Day HH:MM]` property. Deleting entries requires explicit user approval.

### Find open tasks

Resolve `$TODO` first, then run:

```sh
grep -n '^\* TODO' "$TODO"   # open tasks
grep -n '\[ \]' "$TODO"      # unchecked items
```

Check `git branch --show-current` and ignore entries whose `:BRANCH:` names a different branch. Entries without `:BRANCH:` apply to every branch.

### Start implementing a task

Enter this workflow only when the user explicitly asks to implement or start this specific task. Treat **Request** as the spec and **Plan** as the steps. Check the current branch with `git branch --show-current`; do not start a task whose `:BRANCH:` names another branch unless the user says otherwise. Before editing code, re-verify every `file:line` reference against the current branch; if the tree has changed, update the entry first, then implement. Finish by running the entry's Done-when checks.

## Golden rules

- Adding, finding, or updating a task is a terminal operation: do that requested thing, report it, and stop. Discussing, mapping, or planning a task is never an instruction to implement it.
- Enter "Start implementing a task" only when the user explicitly asks to implement or start that specific task. If the user says only add to TODO.org, append the entry and nothing else — no spike, no code, no dependency changes.
- Only record tasks the user asked for; do not add your own backlog items.
- Never mark work done without evidence from tests, builds, or a smoke run.
- Keep entries dense and factual; no filler or restated conversation.
